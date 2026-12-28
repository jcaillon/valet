#!/usr/bin/env bash

# shellcheck source=../../libraries.d/lib-oci
source oci

function main() {
  chmod +x "${PWD}/curl"
  export PATH="${PWD}:${PATH}"
  fs::createTempDirectory
  export MOCK_REGISTRY_STATE="${REPLY}"
  export MOCK_AUTH=bearer

  test_oci::registryLogin
  test_oci::registryPushDirectory
  test_oci::registryPull
}

function test_oci::registryLogin() {
  test::title "oci::registryLogin"

  test::func oci::registryLogin docker.io
  test::func oci::registryLogin ghcr.io
  test::func oci::registryLogin https://GHCR.IO/
  test::func oci::registryLogin registry.gitlab.com
  test::func oci::registryLogin 123456789012.dkr.ecr.us-east-1.amazonaws.com
  test::func oci::registryLogin us-docker.pkg.dev
  test::func oci::registryLogin sample.azurecr.io
  test::func oci::registryLogin custom.example.test
  test::func oci::registryLogin custom.example.test type=gitlab

  test::exit oci::registryLogin http://invalid.example.test
  test::exit oci::registryLogin custom.example.test type=unknown
}

function test_oci::registryPushDirectory() {
  test::title "oci::registryPushDirectory"

  test::exit oci::registryPushDirectory /missing-directory team/image:test

  fs::createTempDirectory
  local input="${REPLY}"
  printf 'hello registry\n' >"${input}/file.txt"

  local registry user type manifestDigest
  for type in github ecr acr; do
    case "${type}" in
    github)
      registry=ghcr.io
      user=user
      MOCK_AUTH=bearer
      ;;
    ecr)
      registry=123456789012.dkr.ecr.us-east-1.amazonaws.com
      user=AWS
      MOCK_AUTH=basic
      ;;
    acr)
      registry=sample.azurecr.io
      user=00000000-0000-0000-0000-000000000000
      MOCK_AUTH=acr
      ;;
    esac

    oci::registryLogin "${registry}" username="${user}" password=secret
    oci::registryPushDirectory "${input}" team/image:test 'annotations=org.test.key=value,other=quoted "value"'
    manifestDigest="${REPLY}"
    if [[ ! ${manifestDigest} =~ ^sha256:[0-9a-f]{64}$ ]]; then
      test::fail "Invalid manifest digest for ${type}."
    fi

    fs::createTempDirectory
    local output="${REPLY}"
    oci::registryPull team/image:test path="${output}"
    if [[ ${REPLY} != "${manifestDigest}" ]]; then
      test::fail "Manifest digest mismatch for ${type}."
    fi
    if [[ ${REPLY_MAP['annotations."org.test.key"']:-} != value ]]; then
      test::fail "Missing annotation for ${type}."
    fi
    if [[ ${REPLY_MAP[annotations.other]:-} != 'quoted "value"' ]]; then
      test::fail "Invalid annotation for ${type}."
    fi
    if [[ ${REPLY_MAP[artifactType]:-} != application/vnd.oci.image.layer.v1.tar ]]; then
      test::fail "Invalid artifact type for ${type}."
    fi
    fs::readFile "${output}/file.txt"
    if [[ ${REPLY} != $'hello registry\n' ]]; then
      test::fail "Pushed file content does not match for ${type}."
    fi
    test::markdown "${type}: pushed and pulled successfully."
  done

  # shellcheck disable=SC2016
  test::exit oci::registryPushDirectory '"${input}"' team/image:bad/tag
}

function test_oci::registryPull() {
  test::title "oci::registryPull"

  MOCK_AUTH=bearer
  oci::registryLogin custom.example.test username=user password=secret
  fs::createTempDirectory
  local input="${REPLY}"
  printf 'layer content\n' >"${input}/file.txt"
  oci::registryPushDirectory "${input}" team/image:test
  local manifestDigest="${REPLY}"

  fs::createTempDirectory
  local output="${REPLY}"
  oci::registryPull team/image:test path="${output}"
  if [[ ${REPLY} != "${manifestDigest}" || ${REPLY_MAP2[layers.length]:-} != 1 ]]; then
    test::fail "Pulled manifest does not match the pushed image."
  fi
  local layerDigest="${REPLY_MAP[layers[0].digest]}"
  local layerSize="${REPLY_MAP[layers[0].size]}"
  fs::readFile "${output}/file.txt"
  if [[ ${REPLY} != $'layer content\n' ]]; then
    test::fail "Extracted file content does not match."
  fi
  test::markdown "Default pull extracts the layer and returns manifest metadata."

  oci::registryPull "team/image@${manifestDigest}" path="${output}" noUntar=true
  if [[ ! -f ${output}/${layerDigest#sha256:}.tar ]]; then
    test::fail "Layer archive is missing."
  fi
  test::markdown "Pull by digest can keep the layer archive."

  oci::registryPull team/image:test path="${output}" noOverride=true
  fs::readFile "${output}/${layerDigest#sha256:}/file.txt"
  if [[ ${REPLY} != $'layer content\n' ]]; then
    test::fail "Isolated layer content does not match."
  fi
  test::markdown "Pull can extract layers into separate directories."

  printf 'second layer\n' >"${input}/file.txt"
  oci::registryPushDirectory "${input}" team/image:test
  oci::registryPull team/image:test path="${output}" noUntar=true
  local secondDigest="${REPLY_MAP[layers[0].digest]}"
  local secondSize="${REPLY_MAP[layers[0].size]}"
  printf '{"schemaVersion":2,"layers":[{"mediaType":"application/vnd.oci.image.layer.v1.tar","digest":"%s","size":%s},{"mediaType":"application/vnd.oci.image.layer.v1.tar","digest":"%s","size":%s}]}' \
    "${layerDigest}" "${layerSize}" "${secondDigest}" "${secondSize}" >"${MOCK_REGISTRY_STATE}/manifest"

  oci::registryPull team/image:test path="${output}"
  if [[ ${REPLY_MAP2[layers.length]:-} != 2 ]]; then
    test::fail "Expected two layers."
  fi
  fs::readFile "${output}/file.txt"
  if [[ ${REPLY} != $'second layer\n' ]]; then
    test::fail "Layers were not extracted in order."
  fi
  oci::registryPull team/image:test path="${output}" noOverride=true
  fs::readFile "${output}/${layerDigest#sha256:}/file.txt"
  if [[ ${REPLY} != $'layer content\n' ]]; then
    test::fail "First isolated layer content does not match."
  fi
  fs::readFile "${output}/${secondDigest#sha256:}/file.txt"
  if [[ ${REPLY} != $'second layer\n' ]]; then
    test::fail "Second isolated layer content does not match."
  fi
  test::markdown "Multiple layers are applied in order or extracted separately."

  export MOCK_CORRUPT=true
  test::exit oci::registryPull team/image:test
  unset MOCK_CORRUPT

  export MOCK_BAD_SIZE=true
  test::exit oci::registryPull team/image:test
  unset MOCK_BAD_SIZE

  export MOCK_INDEX=true
  test::exit oci::registryPull team/image:test
  test::exit oci::registryPull team/image@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  unset MOCK_INDEX

  oci::registryLogin custom.example.test username=user password=secret
  export MOCK_BAD_CHALLENGE=true
  test::exit oci::registryPull team/image:test
  unset MOCK_BAD_CHALLENGE

  export MOCK_BAD_TOKEN=true
  test::exit oci::registryPull team/image:test
  unset MOCK_BAD_TOKEN
}

main
