#!/usr/bin/env bash

# shellcheck source=../../libraries.d/lib-exe
source exe
# shellcheck source=../../libraries.d/lib-fs
source fs
# shellcheck source=../../libraries.d/lib-bash
source bash

function main() {
  test::markdown "For these tests, we will use a special command \`fake\` defined as such:"
  test::exec declare -f fake

  test_exe::invoke
}

function test_exe::invoke() {
  test::title "✅ Testing exe::invoke"

  test::markdown "Normal invocation:"
  test::func exe::invoke fake

  test::markdown "Error, fails (exit):"
  test::exit exe::invoke fake --error

  test::markdown "Error, fails with message (exit):"
  test::exit exe::invoke fake --error --- failMessage="Custom error message."

  test::markdown "Error but with no fail option:"
  test::func exe::invoke fake --error --- noFail=true

  test::markdown "Input stream from string:"
  test::func exe::invoke fake --std-in --- noFail=true stdin="input_stream"

  test::markdown "Input stream from string with trace mode:"
  log::setLevel trace silent=true
  test::func exe::invoke fake --std-in --- noFail=true stdin="input_stream"
  log::setLevel info

  test::markdown "Input stream for file:"
  printf '%s' "Input stream content from a file" >"${GLOBAL_TEST_TEMP_FILE}"
  test::func exe::invoke fake --std-in --- stdinFile="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Make error 1 acceptable:"
  test::func exe::invoke fake --error --- acceptableCodes=1

  test::markdown "Do not redirect the output:"
  test::func exe::invoke fake --- noRedirection=true

  test::markdown "Return the paths instead of content:"
  test::func exe::invoke fake --- replyPathOnly=true

  test::markdown "Use custom files:"
  fs::createTempFile pathOnly=true
  test::func exe::invoke fake --- replyPathOnly=true stderrPath="${REPLY}" stdoutPath="${GLOBAL_TEST_TEMP_FILE}"
  test::cat "${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Append output:"
  echo "test" >"${GLOBAL_TEMPORARY_STDERR_FILE}"
  echo "test" >"${GLOBAL_TEST_TEMP_FILE}"
  test::func exe::invoke fake --- appendRedirect=true stdoutPath="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Append output:"
  echo "test" >"${GLOBAL_TEMPORARY_STDOUT_FILE}"
  echo "test" >"${GLOBAL_TEST_TEMP_FILE}"
  test::func exe::invoke fake --- appendRedirect=true stderrPath="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Group redirects:"
  test::func exe::invoke fake --- groupRedirect=true stdoutPath="${GLOBAL_TEST_TEMP_FILE}"

  test::markdown "Only warn on errors:"
  test::func exe::invoke fake --error --- warnOnFailure=true

  test::markdown "Starting with command:"
  log::setLevel trace silent=true
  chmod +x "${PWD}/fake-command"
  export PATH="${PWD}:${PATH}"
  test::func exe::invoke command fake-command --std-in --- noFail=true stdin="input_stream" failMessage="custom message"
  log::setLevel info

  OSTYPE="msys"
  test::markdown "Auto clean CR on windows."
  exe::invoke fakeWindows
  if [[ ${REPLY} == *$'\r'* || ${REPLY2} == *$'\r'* ]]; then
    test::fail "exe::invoke did not remove Windows CR characters from the output on windows."
  fi

  test::markdown "Keep CR on windows."
  exe::invoke fakeWindows --- keepWindowsCr=true
  if [[ ${REPLY} != *$'\r'* || ${REPLY2} != *$'\r'* ]]; then
    test::fail "exe::invoke did not keep Windows CR characters in the output on windows."
  fi

  test::markdown "retry 3 times, succeed the fourth time"
  RETRY_COUNT=0
  test::func test::func exe::invoke fake --retry 3 --- retryCount=3

  test::markdown "retry 6 times with log at debug level, succeed at the end"
  RETRY_COUNT=0
  log::setLevel debug silent=true
  test::func test::func exe::invoke fake --retry 6 --- retryCount=6 retryBaseDelayMilliseconds=100 retryMaxDelayMilliseconds=1000

  test::markdown "retry 1 times with log at trace level, succeed at the end"
  RETRY_COUNT=0
  log::setLevel trace silent=true
  test::func test::func exe::invoke fake --retry 1 --- retryCount=1

  log::setLevel info

}

function fake() {
  local inputStreamContent

  if [[ $* == *"--std-in"* ]]; then
    bash::readStdIn
    inputStreamContent="${REPLY}"
  fi

  local IFS=" "
  echo "🙈 mocking fake $*"
  if [[ -n ${inputStreamContent:-} ]]; then
    echo "Input stream: <${inputStreamContent}>"
  fi

  echo "INFO: log line from fake mock to stderr" 1>&2

  if [[ $* == *"--error"* ]]; then
    echo "ERROR: returning error from fake" 1>&2
    return 1
  fi

  if [[ ${1:-} == "--retry" ]]; then
    if ((RETRY_COUNT < ${2})); then
      RETRY_COUNT=$((RETRY_COUNT + 1))
      echo "ERROR: retrying fake command, attempt ${RETRY_COUNT}" 1>&2
      return 1
    fi
  fi
}

function fakeWindows() {
  printf "Line 1 with Windows CR\r\nLine 2 with Windows CR\r\n"
  printf "Error line 1 with Windows CR\r\nError line 2 with Windows CR\r\n" 1>&2
}

function bash::sleep() {
  log::debug "🙈 mocking sleep with arguments: $*"
}

main
