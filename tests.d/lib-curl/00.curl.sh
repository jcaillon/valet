#!/usr/bin/env bash

# shellcheck source=../../libraries.d/lib-curl
source curl
# shellcheck source=../../libraries.d/lib-fs
source fs
# shellcheck source=../../libraries.d/lib-exe
source exe

function main() {
  # override curl for the tests
  chmod +x "${PWD}/curl"
  export PATH="${PWD}:${PATH}"

  test_curl::download
  test_curl::request
}

function test_curl::download() {
  test::title "✅ Testing curl::download"

  test::markdown "Writing to an output file:"
  test::func curl::download https://fuu --code 200 --- acceptableCodes=200 output="${GLOBAL_TEST_TEMP_FILE}"
  test::cat "${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Downloading to a temp file:"
  test::func curl::download https://fuu --code 200 --- acceptableCodes=200

  test::markdown "Getting a 500 error with fail mode on:"
  test::exit curl::download https://fuu --code 500 --- acceptableCodes=200 output="${GLOBAL_TEST_TEMP_FILE}" failMessage="Download failed with HTTP 500"

  test::markdown "Getting a 500 error with fail mode off:"
  test::func curl::download https://fuu --code 500 --- noFail=true acceptableCodes=200 output="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "A transfer failure after HTTP 200 is not successful:"
  test::func curl::download https://fuu --code 200 --fail-after-code --- noFail=true acceptableCodes=200 output="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Getting an acceptable 400 error:"
  test::func curl::download https://fuu --code 400 --- acceptableCodes='200,400,401' output="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Getting an acceptable 201 with debug mode on"
  test::exec log::setLevel debug
  test::func curl::download https://fuu --code 201 --- noFail=true output="${GLOBAL_TEST_TEMP_FILE}"
  test::exec log::setLevel info
}

function test_curl::request() {
  test::title "✅ Testing curl::request"
  local -i exitCode

  test::markdown "Getting 200:"
  test::func curl::request https://fuu --code 200 --- acceptableCodes=200

  test::markdown "Getting 500 with fail mode off:"
  test::func curl::request https://fuu --code 500 --- noFail=true

  test::markdown "A transfer failure is propagated:"
  test::func curl::request https://fuu --code 200 --fail-after-code --- noFail=true acceptableCodes=200
  test::exit curl::request https://fuu --code 200 --fail-after-code --- acceptableCodes=200 failMessage="Request failed after HTTP 200"

  test::markdown "Getting 500 with fail mode on:"
  test::exit curl::request https://fuu --code 500 --- acceptableCodes=200

  export NO_CURL_CONTENT=true

  test::markdown "Getting 200 with no content and debug mode on:"
  test::exec log::setLevel debug
  test::func curl::request https://fuu --code 200 --- acceptableCodes=200
  test::exec log::setLevel info

  unset NO_CURL_CONTENT
}

main
