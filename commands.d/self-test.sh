#!/usr/bin/env bash
# author: github.com/jcaillon
# description: this script is a valet command

# shellcheck source=self-test-utils
source ./self-test-utils
# shellcheck source=../libraries.d/lib-string
source string
# shellcheck source=../libraries.d/lib-progress
source progress
# shellcheck source=../libraries.d/lib-bash
source bash
# shellcheck source=../libraries.d/lib-coproc
source coproc
# shellcheck source=../libraries.d/lib-fs
source fs
# shellcheck source=../libraries.d/lib-time
source time
# shellcheck source=../libraries.d/lib-variable
source variable
# shellcheck source=../libraries.d/lib-assert
source assert

#===============================================================
# >>> command: self test
#===============================================================
: <<"COMMAND_YAML"
command: self test
function: selfTest
author: github.com/jcaillon
shortDescription: Test your valet custom commands.
description: |-
  Test your valet custom commands using approval tests approach.
options:
- name: -d, --extensions-directory <path>
  description: |-
    The path to your valet extensions directory.

    Each sub directory named ⌜.tests.d⌝ in an extension will be considered as a test directory containing a test.sh file.
- name: -a, --auto-approve
  description: |-
    The received test result files will automatically be approved.
- name: -r, --replay-failed-tests
  description: |-
    Replay the failed tests from the previous run (or run all tests if none failed).
- name: -c, --core
  description: |-
    Test the valet core functions and commands instead of the user commands.

    This option is intended to be used by people modifying valet itself.
- name: -i, --include <pattern>
  description: |-
    A regex pattern to include only the test suites (path) that match the pattern.

    The name of the test suite is given by the name of the directory containing the .sh test files.

    Example: --include '(1|commands)'
- name: -e, --exclude <pattern>
  description: |-
    A regex pattern to exclude all the test suites (path) that match the pattern.

    The name of the test suite is given by the name of the directory containing the .sh test files.

    Example: --exclude '(1|commands)'
- name: -p, --parallel-test-suites <number>
  default: 8
  description: |-
    The number of test suites to run in parallel.
examples:
- name: self test
  description: |-
    Run all the tests found in the valet extensions directory.
- name: self test -a
  description: |-
    Run all the tests found in the valet extensions directory and automatically approve the results.
- name: self test -i '(my-thing|my-stuff)'
  description: |-
    Run only the test suites that match the regex pattern ⌜(my-thing|my-stuff)⌝.
COMMAND_YAML
function selfTest() {
  command::parseArguments "$@"
  eval "${REPLY}"
  command::checkParsedResults

  # TODO: add an interactive to accept the changes one by one (pause and interactively ask the user for each diff)

  time::getProgramElapsedMicroseconds
  local startTimeInMicroSeconds="${REPLY}"

  # set the options
  local _TEST_AUTO_APPROVE _TEST_INCLUDE_PATTERN _TEST_EXCLUDE_PATTERN
  if [[ -n ${autoApprove:-} ]]; then
    _TEST_AUTO_APPROVE="true"
  fi
  if [[ -n ${include:-} ]]; then
    log::info "Including only test suites that match the pattern ⌜${include}⌝."
    _TEST_INCLUDE_PATTERN="${include}"
  fi
  if [[ -n ${exclude:-} ]]; then
    log::info "Excluding all test suites that match the pattern ⌜${exclude}⌝."
    _TEST_EXCLUDE_PATTERN="${exclude}"
  fi

  _TEST_NB_PARALLEL_TEST_SUITES="${parallelTestSuites:-}"
  log::debug "Running up to ⌜${_TEST_NB_PARALLEL_TEST_SUITES}⌝ test suites in parallel."

  # user extension directory
  if [[ -z ${extensionsDirectory:-} ]]; then
    core::getExtensionsDirectory
    extensionsDirectory="${REPLY}"
  fi

  # check what will be used to display the diff between received and approved files
  selfTestUtils_setupDiffCommand

  selfTestUtils_prepareModifiedTrapFunctions

  GLOBAL_TEST_IMPLEMENTATION_FAILURE_STATUS=241
  GLOBAL_TEST_APPROVAL_FAILURE_STATUS=242
  GLOBAL_TEST_SKIPPED_STATUS=243

  local -i _TEST_FAILURE_STATUS=0
  local -a \
    _TEST_FAILED_TEST_SUITE_NAMES=() \
    _TEST_FAILED_TEST_SUITE_DIRECTORIES=() \
    _TEST_SKIPPED_TEST_SUITE_NAMES=()

  if [[ ${core:-} == "true" && ! -d ${GLOBAL_INSTALLATION_DIRECTORY}/tests.d ]]; then
    core::fail "The valet core tests directory ⌜${GLOBAL_INSTALLATION_DIRECTORY}/tests.d⌝ does not exist, cannot run core tests."
  fi

  # re-build the commands either for the core or user directory and store the output
  # in a temporary directory to be used by the tests (avoid rebuilding in each test suite)
  progress::start template="<spinner> <message>" message="Rebuilding commands..."
  fs::createTempDirectory
  local buildOutputDirectory="${REPLY}"

  # core test suites
  if [[ ${core} == "true" ]]; then
    # we need to rebuild the commands for the core commands only
    selfTestUtils_rebuildCommands --extensions-directory "${GLOBAL_INSTALLATION_DIRECTORY}/no-directory" --extra-extension-directories "${GLOBAL_INSTALLATION_DIRECTORY}/tests.d/.mock-extension,${GLOBAL_INSTALLATION_DIRECTORY}/showcase.d" --output "${buildOutputDirectory}"
  else
    # rebuild the commands for the user dir
    selfTestUtils_rebuildCommands --extensions-directory "${extensionsDirectory}" --output "${buildOutputDirectory}"
  fi

  # prepare a list of all the test suites to run (with extra info for each test suite)
  progress::update message="Listing test suites to run..."
  local -a \
    _TEST_SUITE_NAMES=() \
    _TEST_SUITE_DIRECTORIES=() \
    _TEST_COMMANDS=()

  if [[ ${replayFailedTests:-} == "true" ]]; then
    # replay the failed tests from the previous run (or run all tests if none failed)
    variable::deserialize user-data/failed-test-directories
    eval "${REPLY}"
    if [[ ${_TEST_FAILED_TEST_SUITE_FOR_CORE:-false} == "${core}" && ${#_TEST_FAILED_TEST_SUITE_DIRECTORIES[@]} -gt 0 ]]; then
      log::info "Replying ⌜${#_TEST_FAILED_TEST_SUITE_DIRECTORIES[@]}⌝ failed test suites from the previous run."
      selfTest_addTestSuitesFromArray _TEST_FAILED_TEST_SUITE_DIRECTORIES "${buildOutputDirectory}"
      _TEST_FAILED_TEST_SUITE_DIRECTORIES=()
    else
      log::info "No failed test suite found from the previous run, running all test suites."
    fi
  fi

  if ((${#_TEST_SUITE_NAMES[@]} == 0)); then
    if [[ ${core:-false} == "true" ]]; then
      # core test suites
      selfTest_addTestSuites "${GLOBAL_INSTALLATION_DIRECTORY}/tests.d" "${buildOutputDirectory}"

      # now we can also test the commands in showcase.d if the directory is there
      if [[ -d ${GLOBAL_INSTALLATION_DIRECTORY}/showcase.d ]]; then
        selfTest_addTestSuites "${GLOBAL_INSTALLATION_DIRECTORY}/showcase.d/tests.d" "${buildOutputDirectory}"
      else
        log::warning "The valet showcase directory ⌜${GLOBAL_INSTALLATION_DIRECTORY}/showcase.d⌝ does not exist, cannot run the tests on the core showcase."
      fi

    else
      # user test suites
      fs::listDirectories "${extensionsDirectory}"
      local extensionDirectory
      for extensionDirectory in "${REPLY_ARRAY[@]}"; do
        if [[ -d ${extensionDirectory}/tests.d ]]; then
          selfTest_addTestSuites "${extensionDirectory}/tests.d" "${buildOutputDirectory}"
        fi
      done
    fi
  fi

  progress::stop

  time::getProgramElapsedMicroseconds
  local runStartTimeInMicroSeconds="${REPLY}"
  time::getHumanTimeFromMicroseconds $((REPLY - startTimeInMicroSeconds)) format="%S seconds and %l ms"
  log::info "Found ${#_TEST_SUITE_NAMES[@]} test suites (it took ${REPLY})."

  # run all tests suites
  progress::start message="Running test suites."

  coproc::runInParallel _TEST_COMMANDS \
    maxInParallel="${_TEST_NB_PARALLEL_TEST_SUITES}" \
    onCompletedFunction=selfTest_parallelCallback \
    printRedirectedLogs=true

  progress::stop

  time::getProgramElapsedMicroseconds
  time::getHumanTimeFromMicroseconds $((REPLY - runStartTimeInMicroSeconds)) format="%S seconds and %l ms"
  log::info "Total time running tests: ⌜${REPLY}⌝."

  if ((${#_TEST_SKIPPED_TEST_SUITE_NAMES[@]} > 0)); then
    local skippedMessage
    skippedMessage="A total of ⌜${#_TEST_SKIPPED_TEST_SUITE_NAMES[@]}⌝ out of ${#_TEST_SUITE_NAMES[@]} test(s) were skipped because they were not applicable:"$'\n'
    local skippedTestSuite
    for skippedTestSuite in "${_TEST_SKIPPED_TEST_SUITE_NAMES[@]}"; do
      skippedMessage+=$'\n'"- ${skippedTestSuite}"
    done
    log::warning "${skippedMessage}"
  fi

  # record the failed tests so we can replay them later
  _TEST_FAILED_TEST_SUITE_FOR_CORE="${core}"
  variable::serialize user-data/failed-test-directories _TEST_FAILED_TEST_SUITE_DIRECTORIES _TEST_FAILED_TEST_SUITE_FOR_CORE

  if ((${#_TEST_FAILED_TEST_SUITE_NAMES[@]} > 0)); then
    local failMessage
    failMessage="A total of ⌜${#_TEST_FAILED_TEST_SUITE_NAMES[@]}⌝ out of ${#_TEST_SUITE_NAMES[@]} test(s) failed:"$'\n'
    local failedTestSuite
    for failedTestSuite in "${_TEST_FAILED_TEST_SUITE_NAMES[@]}"; do
      failMessage+=$'\n'"- ${failedTestSuite}"
    done
    if [[ ${_TEST_AUTO_APPROVE:-false} == "true" ]]; then
      failMessage+=$'\n'$'\n'"The received test result files were automatically approved."
      failMessage+=$'\n'"Run the tests again to verify that they pass."
      log::warning "${failMessage}"
    else
      failMessage+=$'\n'$'\n'"Check for the test errors in the logs above."
      if ((_TEST_FAILURE_STATUS == GLOBAL_TEST_APPROVAL_FAILURE_STATUS)); then
        failMessage+=$'\n'$'\n'"You should review the difference in the logs above or by manually comparing each ⌜**.received.md⌝ files with ⌜**.approved.md⌝ files."
        failMessage+=$'\n'$'\n'"If the differences are OK, approve the changes by running this command again with the option ⌜-a⌝."
      fi
      core::fail "${failMessage}"
    fi
  elif ((${#_TEST_SUITE_NAMES[@]} > 0)); then
    log::success "A total of ⌜${#_TEST_SUITE_NAMES[@]}⌝ tests passed!"
  else
    log::warning "No eligible test suites found."
  fi
}

# ## selfTest_addTestSuites
#
# Add all the test suites in the given `tests.d` directory to the global test suite lists.
function selfTest_addTestSuites() {
  local \
    testsDotDirectory="${1}" \
    testUserDataDirectory="${2}"

  log::debug "Adding all test suites in directory ⌜${testsDotDirectory}⌝."

  # make a list of all test suite directories
  fs::listPaths "${testsDotDirectory}" filter=selfTest_filterTestSuiteDirectories

  if ((${#REPLY_ARRAY[@]} == 0)); then
    log::info "No matching test suites found in directory ⌜${testsDotDirectory}⌝."
    return 0
  fi
  log::info "Found ⌜${#REPLY_ARRAY[@]}⌝ test suites from directory ⌜${testsDotDirectory}⌝."

  local testDirectory
  for testDirectory in "${REPLY_ARRAY[@]}"; do
    _TEST_SUITE_NAMES+=("${testDirectory##*/}")
    _TEST_SUITE_DIRECTORIES+=("${testDirectory}")
    _TEST_COMMANDS+=("selfTest_runSingleTestSuite '${testDirectory}' '${testUserDataDirectory}'")
  done
}

# ## selfTest_addTestSuitesFromArray
#
# Add all the test suites from a list of directories to the global test suite lists.
function selfTest_addTestSuitesFromArray() {
  local -n directories="${1}"
  local testUserDataDirectory="${2}"

  local testDirectory
  for testDirectory in "${directories[@]}"; do
    if ! selfTest_filterTestSuiteDirectories "${testDirectory}"; then
      continue
    fi
    _TEST_SUITE_NAMES+=("${testDirectory##*/}")
    _TEST_SUITE_DIRECTORIES+=("${testDirectory}")
    _TEST_COMMANDS+=("selfTest_runSingleTestSuite '${testDirectory}' '${testUserDataDirectory}'")
  done
}

# ## selfTest_filterTestSuiteDirectories
#
# Filter function for the test suite directories.
function selfTest_filterTestSuiteDirectories() {
  local testDirectory="${1}"

  # skip if not a directory or hidden dir
  if [[ ! -d ${testDirectory} ]]; then
    return 1
  fi

  # skip if the test directory does not match the include pattern
  if [[ -n ${_TEST_INCLUDE_PATTERN:-} && ! (${testDirectory} =~ ${_TEST_INCLUDE_PATTERN}) ]]; then
    log::debug "Skipping test ⌜${testDirectory}⌝ because it does not match the include pattern."
    return 1
  fi

  # skip if the test directory matches the exclude pattern
  if [[ -n ${_TEST_EXCLUDE_PATTERN:-} && ${testDirectory} =~ ${_TEST_EXCLUDE_PATTERN} ]]; then
    log::debug "Skipping test ⌜${testDirectory}⌝ because it matches the exclude pattern."
    return 1
  fi
}

# ## selfTest_parallelCallback
#
# Callback function for the parallel run of test suites.
# Called when a test suite is completed (either successfully or not).
#
# It updates the progress bar and displays the output of the test suite.
function selfTest_parallelCallback() {
  local -i index="${1}"
  local -i exitCode="${2}"
  local -i percent="${3}"

  progress::update percent="${percent}" message="Done running test suite ⌜${_TEST_SUITE_NAMES[index]}⌝."

  if ((exitCode == GLOBAL_TEST_SKIPPED_STATUS)); then
    # the test was purposefully cancelled because it is not applicable, we don't consider it as a failure
    _TEST_SKIPPED_TEST_SUITE_NAMES+=("${_TEST_SUITE_NAMES[index]}")
  elif ((exitCode != 0)); then
    _TEST_FAILED_TEST_SUITE_NAMES+=("${_TEST_SUITE_NAMES[index]}")
    _TEST_FAILED_TEST_SUITE_DIRECTORIES+=("${_TEST_SUITE_DIRECTORIES[index]}")
    if ((exitCode > _TEST_FAILURE_STATUS)); then
      _TEST_FAILURE_STATUS="${exitCode}"
    fi
  fi
  REPLY=0
}

# ## selfTest_runSingleTestSuite
#
# Run a single test suite.
#
# - $1: the directory containing the test suite
#
function selfTest_runSingleTestSuite() {
  GLOBAL_TEST_SUITE_DIRECTORY="${1}"
  local testUserDataDirectory="${2}"

  GLOBAL_TESTS_D_DIRECTORY="${GLOBAL_TEST_SUITE_DIRECTORY%/*}"
  GLOBAL_TEST_SUITE_NAME="${GLOBAL_TEST_SUITE_DIRECTORY##*/}"

  log::debug "Running test suite ⌜${GLOBAL_TEST_SUITE_DIRECTORY}⌝."

  # make a list of all test scripts
  local -a testScripts=()
  local testScript IFS=' '
  for testScript in "${GLOBAL_TEST_SUITE_DIRECTORY}"/*.sh; do
    # skip if not a file
    if [[ ! -f "${testScript}" ]]; then
      continue
    fi
    testScripts+=("${testScript}")
  done

  if ((${#testScripts[@]} == 0)); then
    log::info "No test scripts found in test suite ⌜${GLOBAL_TEST_SUITE_DIRECTORY}⌝."
    return 0
  fi

  GLOBAL_TEST_BASE_TEMPORARY_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY}/tmp-${BASHPID}.${GLOBAL_TEST_SUITE_NAME:0:7}"
  GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY}/output-${BASHPID}.${GLOBAL_TEST_SUITE_NAME:0:7}"
  GLOBAL_TEST_STANDARD_OUTPUT_FILE="${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}/stdout"
  GLOBAL_TEST_STANDARD_ERROR_FILE="${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}/stderr"
  GLOBAL_TEST_REPORT_FILE="${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}/report"
  GLOBAL_TEST_STACK_FILE="${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}/stack"
  GLOBAL_TEST_LOG_FILE="${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}/log"
  command mkdir -p "${GLOBAL_TEST_OUTPUT_TEMPORARY_DIRECTORY}"
  exec {GLOBAL_FD_TEST_LOG}>"${GLOBAL_TEST_LOG_FILE}"

  # write the test suite title
  printf "%s\n\n" "# Test suite ${GLOBAL_TEST_SUITE_NAME}" >"${GLOBAL_TEST_REPORT_FILE}"

  # run the test scripts
  log::info "⌜${GLOBAL_TEST_SUITE_NAME}⌝:"
  local treeString="  ├─" treePadding="  │  "
  local -i nbScriptsDone=0
  for testScript in "${testScripts[@]}"; do
    GLOBAL_TEST_SUITE_SCRIPT_NAME="${testScript##*/}"
    if ((nbScriptsDone == ${#testScripts[@]} - 1)); then
      treeString="  ╰─"
      treePadding="     "
    fi
    log::printString "${treeString} ${GLOBAL_TEST_SUITE_SCRIPT_NAME}" newLinePadString="${treePadding}"

    # write the test script name
    printf "%s\n\n" "## Test script ${GLOBAL_TEST_SUITE_SCRIPT_NAME%.sh}" >>"${GLOBAL_TEST_REPORT_FILE}"

    # Run the test script in a subshell.
    # This way each test script can define any vars or functions without polluting
    # the global execution of the tests.
    bash::runInSubshell selfTest_runSingleTest "${testScript}" "${testUserDataDirectory}"
    local exitCode="${REPLY_CODE}"

    if ((exitCode != 0)); then
      # Handle an error that occurred in the test script.
      # If the error happened in the test script, we will have capture the stack trace in a file so we can read it.

      # get the stack trace at script exit
      fs::readFile "${GLOBAL_TEST_STACK_FILE}"
      REPLY="${REPLY//declare --/}"
      eval "${REPLY//declare -a/}"

      local scriptGotError=false
      if [[ -n ${GLOBAL_MOCK_STACK_FUNCTION_NAMES_ERR:-} ]]; then
        scriptGotError=true
        GLOBAL_MOCK_STACK_FUNCTION_NAMES=("${GLOBAL_MOCK_STACK_FUNCTION_NAMES_ERR[@]}")
        GLOBAL_MOCK_STACK_SOURCE_FILES=("${GLOBAL_MOCK_STACK_SOURCE_FILES_ERR[@]}")
        GLOBAL_MOCK_STACK_LINE_NUMBERS=("${GLOBAL_MOCK_STACK_LINE_NUMBERS_ERR[@]}")
      fi

      # find the line number of the test script that failed
      local lineNumber=""
      local -i stackIndex=0
      for stackIndex in "${!GLOBAL_MOCK_STACK_SOURCE_FILES[@]}"; do
        if [[ "${GLOBAL_MOCK_STACK_SOURCE_FILES[stackIndex]}" == "${testScript}" && ${stackIndex} -gt 0 ]]; then
          lineNumber="${GLOBAL_MOCK_STACK_LINE_NUMBERS[stackIndex - 1]}"
          break
        fi
      done

      if ((exitCode == GLOBAL_TEST_SKIPPED_STATUS)); then
        # the function test::skipTestSuite was called
        # Can be reproduced by inserting a `test::skipTestSuite` call in the test script.
        fs::readFile "${GLOBAL_TEST_LOG_FILE}"
        log::info "The test script ⌜${testScript##*/}⌝ at line ⌜${lineNumber}⌝ required to skip the test suite because it is not applicable:"$'\n\n'"${REPLY%$'\n'}"$'\n\n'"test::skipTestSuite called in ⌜${testScript/#"${GLOBAL_PROGRAM_STARTED_AT_DIRECTORY}/"/}:${lineNumber}⌝."
        log::printCallStack stackToSkip=0 stackToSkipAtEnd=11
        core::exit "${GLOBAL_TEST_SKIPPED_STATUS}" silent=true
      fi

      selfTestUtils_displayTestLogs
      selfTestUtils_displayTestSuiteOutputs

      if ((exitCode == GLOBAL_TEST_IMPLEMENTATION_FAILURE_STATUS)); then
        # the function test::fail was called
        # Can be reproduced by inserting a `test::fail` call in the test script.
        fs::readFile "${GLOBAL_TEST_LOG_FILE}"
        log::error "The test script ⌜${testScript##*/}⌝ at line ⌜${lineNumber}⌝ failed because an error was explicitly thrown in the test script:"$'\n\n'"${REPLY}"$'\n'"test::fail called in ⌜${testScript/#"${GLOBAL_PROGRAM_STARTED_AT_DIRECTORY}/"/}:${lineNumber}⌝."
        log::printCallStack stackToSkip=0 stackToSkipAtEnd=11

      elif [[ ${scriptGotError} == "true" ]]; then
        # there was an error in the test script (coding mistake)
        # Can be reproduced by inserting a `((0/0))` in the test script.
        log::error "The test script ⌜${testScript##*/}⌝ at line ⌜${lineNumber}⌝ had an error and exited with code ⌜${exitCode}⌝."$'\n'"Test scripts will exit if a command ends with an error (shell option to exit on error)."$'\n\n'"If you expect a tested function or command to fail, use one of these two methods to display the failure without exiting the script:"$'\n\n'"- myCommandThatFails || echo 'failed as expected with code \$?'"$'\n'"- test::exec myCommandThatFails"$'\n\n'"Error in ⌜${testScript/#"${GLOBAL_PROGRAM_STARTED_AT_DIRECTORY}/"/}:${lineNumber}⌝:"

        log::printTrappedBashCommand
        log::printCallStack stackToSkip=1 stackToSkipAtEnd=11
      else
        # the test script exited with an error code
        # Can be reproduced by inserting a `exit 1` in the test script.
        log::error "The test script ⌜${testScript##*/}⌝ at line ⌜${lineNumber}⌝ exited with code ⌜${exitCode}⌝."$'\n'"Test scripts must not exit or return an error (shell options are set to exit on error)."$'\n\n'"If you expect a tested function or command to exit, run it in a subshell using one of these two methods:"$'\n\n'"- (myCommandThatFails) || echo 'failed as expected with code \${PIPESTATUS[0]:-}'"$'\n'"- test::exit myCommandThatFails"$'\n\n'"Exited in ⌜${testScript/#"${GLOBAL_PROGRAM_STARTED_AT_DIRECTORY}/"/}:${lineNumber}⌝:"
        log::printCallStack stackToSkip=1 stackToSkipAtEnd=11
      fi

      # exit with an error if there were errors in the test scripts
      core::exit 1 silent=true

    elif [[ -s "${GLOBAL_TEST_STANDARD_OUTPUT_FILE}" || -s "${GLOBAL_TEST_STANDARD_ERROR_FILE}" ]]; then
      selfTestUtils_displayTestLogs
      selfTestUtils_displayTestSuiteOutputs
      log::error "The test script had un-flushed when it ended."$'\n'$'\n'"Everything that gets printed to the standard or error output during a test must be flushed to the report. You can use ⌜test::flush⌝ to do that (or other test functions)."$'\n'$'\n'"Error in ⌜${testScript/#"${GLOBAL_PROGRAM_STARTED_AT_DIRECTORY}/"/}⌝."

      # exit with an error if there were errors in the test scripts
      core::exit 1 silent=true
    fi

    nbScriptsDone+=1
  done

  # compare the test suite outputs with the approved files
  if ! selfTestUtils_compareWithApproved "${GLOBAL_TEST_SUITE_DIRECTORY}" "${GLOBAL_TEST_REPORT_FILE}"; then
    selfTestUtils_displayTestLogs
    core::exit "${GLOBAL_TEST_APPROVAL_FAILURE_STATUS}" silent=true
  fi

  if log::isDebugEnabled; then
    selfTestUtils_displayTestLogs
  fi
  core::exit 0 silent=true
}

# ## selfTest_runSingleTest
#
# Run a single test script.
#
# It will redirect the standard output and error output to files and run the test script.
function selfTest_runSingleTest() {
  local testScript="${1}"
  local testUserDataDirectory="${2}"

  pushd "${GLOBAL_TEST_SUITE_DIRECTORY}" 1>/dev/null

  # Set the value of Valet variables to ensure consistency in the tests
  selfTestUtils_setupValetForConsistency

  # setup the temp locations for this test suite (cleanup is done at self test command level since
  # we create everything in the original temp directory)
  unset -v VALET_CONFIG_RUNTIME_DIRECTORY VALET_CONFIG_TEMP_DIRECTORY XDG_RUNTIME_DIR
  export TMPDIR="${GLOBAL_TEST_BASE_TEMPORARY_DIRECTORY}"

  # reset the temporary location (to have consistency when using fs::createTempDirectory for example)
  if [[ -d ${GLOBAL_TEST_BASE_TEMPORARY_DIRECTORY} ]]; then
    command rm -rf "${GLOBAL_TEST_BASE_TEMPORARY_DIRECTORY}"
  fi
  fs::setupTempFileGlobalVariable
  fs::cleanTempFiles
  command mkdir -p "${GLOBAL_TEST_BASE_TEMPORARY_DIRECTORY}"

  # set a new user directories so that commands are correctly recreated if calling
  # valet from a test
  command cp -R "${testUserDataDirectory}" "${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"
  export VALET_CONFIG_EXTENSIONS_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"
  export VALET_CONFIG_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"
  export VALET_CONFIG_USER_DATA_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"
  export VALET_CONFIG_USER_CACHE_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"
  export VALET_CONFIG_USER_STATE_DIRECTORY="${GLOBAL_TEMPORARY_DIRECTORY_PREFIX}.valet.d"

  # shellcheck disable=SC2034
  GLOBAL_TEST_TEMP_FILE="${GLOBAL_TEMPORARY_FILE_PREFIX}-temp"

  # redirect the standard output and error output to files
  exec 1>"${GLOBAL_TEST_STANDARD_OUTPUT_FILE}"
  exec 2>"${GLOBAL_TEST_STANDARD_ERROR_FILE}"
  test::fixStdErrFileDescriptors

  # modify the trap functions to capture the stack trace at script exit/error
  eval "${_TEST_TRAP_FUNCTIONS_MODIFIED}"

  # run a custom user script before the tests if it exists
  selfTestUtils_runHookScript "${GLOBAL_TESTS_D_DIRECTORY}/before-tests"

  # TODO: ideally, we want to unset all included lib functions here because otherwise
  # a test can be successful even if include was not called. But be careful to only unset functions
  # comming from libs (and not the one from core!).
  # Other problem, the lib-test itself does load some other libs :/

  # run the test
  # shellcheck disable=SC1090
  builtin source "${testScript}"

  # run a custom user scrip after the test if it exists
  selfTestUtils_runHookScript "${GLOBAL_TESTS_D_DIRECTORY}/after-tests"

  selfTestUtils_makeReplacementsInReport
}
