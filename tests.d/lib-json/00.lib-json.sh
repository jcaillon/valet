#!/usr/bin/env bash

# shellcheck source=../../libraries.d/lib-json
source json
# shellcheck source=../../libraries.d/lib-fs
source fs

function main() {
  test_json::parseFile
  test_json::compare
  test_json::reset
}

function test_json::parseFile() {
  local file jsonData

  test::title "Testing json::parseFile function"
  fs::listFiles "resources/ok"
  for file in "${REPLY_ARRAY[@]}"; do
    test::cat "${file}"
    test::func json::parseFile "${file}"
  done

  test::title "Testing json parsing with noFail"
  test::func json::parseFile "resources/ok/object.json" noFail=true
  fs::readFile "resources/ok/object.json"
  jsonData="${REPLY}"
  test::func json::parseString jsonData noFail=true

  test::title "Testing KO json::parseFile and json::parseString functions"
  fs::listFiles "resources/ko"
  for file in "${REPLY_ARRAY[@]}"; do
    test::cat "${file}"
    test::func json::parseFile "${file}" noFail=true
    test::exit json::parseFile "${file}"
    fs::readFile "${file}"
    jsonData="${REPLY}"
    test::func json::parseString jsonData noFail=true
    test::exit json::parseString jsonData
  done

  test::title "Testing json parsing with visitor"
  test::exec json::parseFile "resources/ok/object.json" onKeyValueFunction=jsonVisitor
  fs::readFile "resources/ok/object.json"
  jsonData="${REPLY}"
  test::exec json::parseString jsonData onKeyValueFunction=jsonVisitor
}

function test_json::compare() {
  test::title "Testing the results of json::parseFile and json::parseString"
  local file jsonData outputFromFile outputFromString
  fs::listFiles "resources/ok"
  for file in "${REPLY_ARRAY[@]}"; do
    json::parseFile "${file}"
    stringifyReplyMaps
    outputFromFile="${REPLY}"

    fs::readFile "${file}"
    jsonData="${REPLY}"
    json::parseString jsonData
    stringifyReplyMaps
    outputFromString="${REPLY}"

    if [[ ${outputFromFile} != "${outputFromString}" ]]; then
      test::fail "The output from json::parseFile and json::parseString differs for file ${file@Q}:"$'\n'"outputFromFile:"$'\n'"${outputFromFile}"$'\n\n'"outputFromString:"$'\n'"${outputFromString}"
    fi
  done

  test::markdown "Outputs of json::parseFile and json::parseString are equal for all valid files."
}

function test_json::reset() {
  test::title "Testing results are replaced between parses"
  test::func parseTwice
}

function stringifyReplyMaps() {
  REPLY=""
  local varName key quoted
  for varName in REPLY_MAP REPLY_MAP2; do
    local -n associativeArrayNameRef="${varName}"
    REPLY+="${varName}=("$'\n'
    local -a keys=("${!associativeArrayNameRef[@]}")
    include array
    array::sort keys
    for key in "${keys[@]}"; do
      printf -v quoted '%q' "${associativeArrayNameRef[${key}]}"
      REPLY+="['${key}']=${quoted}"$'\n'
    done
    REPLY+=")"$'\n'
  done
}

function jsonVisitor() {
  local key="${1}"
  if [[ ! -v REPLY_MAP[${key}] ]]; then
    test::fail "jsonVisitor: The key ${key@Q} is not in the REPLY_MAP associative array."
  fi
  printf '%s = %s (%s)\n' "${key}" "${REPLY_MAP[${key}]}" "${REPLY_MAP2[${key}]:-string}"
}

function parseTwice() {
  local jsonData='{"first": [1, 2]}'
  json::parseString jsonData
  jsonData='{"second": false}'
  json::parseString jsonData
}

main
