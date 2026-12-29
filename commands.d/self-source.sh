#!/usr/bin/env bash
# author: github.com/jcaillon
# description: this script is a valet command

#===============================================================
# >>> command: self source
#===============================================================

: <<"COMMAND_YAML"
command: self source
function: selfSource
hideInMenu: true
author: github.com/jcaillon
shortDescription: Returns a string that can be evaluated to source Valet functions in bash.
description: |-
  If you want to use Valet functions directly in bash, you can use this command like this:

  ```bash
  eval "$(valet self source)"
  ```

  This will source valet to be able to use its functions as if you were in a command script.

  You can optionally export all the functions if needed.

  If you are inside a script (and not inside a shell prompt), you can alternatively use (this equivalent command):

  ```bash
  source "$(valet --source)"
  ```
options:
- name: -a, --source-all-functions
  description: |-
    Will immediately source all the libraries functions.
- name: -E, --no-exit
  description: |-
    Override the ⌜core::fail⌝ and ⌜core::exit⌝ functions to not exit the script.
- name: -p, --prompt-mode
  description: |-
    Source valet functions with modifications to be used in a shell prompt.
    This will disable all traps and override the ⌜core::fail⌝ and ⌜core::exit⌝ functions to not exit the shell.
examples:
- name: !eval "$(valet self source)"
  description: |-
    Source valet functions in your bash session.
    You can then can then use valet function as if you were in a command script.
    Perfect for CI/CD pipelines.
- name: !eval "$(valet self source --prompt-mode)"
  description: |-
    The preferred mode to source valet functions in your shell prompt.
COMMAND_YAML
function selfSource() {
  command::parseArguments "$@"
  eval "${REPLY}"
  command::checkParsedResults

  local output=""

  if [[ ${promptMode:-} == "true" ]]; then
    noExit=true
    # can be used to check if the script is running in a prompt or not
    # must be set before calling the core lib
    output+="GLOBAL_SOURCED_FOR_PROMPT=true;"$'\n'
  fi

  # source valet core library
  output+="source \"${GLOBAL_INSTALLATION_DIRECTORY}/libraries.d/main\""$'\n'

  if [[ ${sourceAllFunctions:-} == "true" ]]; then
    # source all libraries
    local library
    for library in "${GLOBAL_INSTALLATION_DIRECTORY}/libraries.d/lib-"*; do
      local libraryName="${library##*lib-}"
      libraryName="${libraryName%lib-}"
      log::trace "Sourcing library: ⌜${libraryName}⌝."
      output+="source ${libraryName}"$'\n'
    done
  fi

  if [[ ${noExit:-} == "true" ]]; then
    output+="function core::fail() { log::error \"\$@\"; }"$'\n'
    output+="function core::exit() { local exitCode=\${1:-0} silent=false IFS=\$' '; shift 1; eval \"local a= \${*@Q}\"; if [[ \${silent} != \"true\" ]]; then log::error \"Caught exit with code \${exitCode}:\"; fi; }"$'\n'
    output+="set +o errexit"$'\n'
  fi

  if [[ ${promptMode} == "true" ]]; then
    # disable all traps
    output+="trap SIGINT; trap SIGQUIT; trap SIGHUP; trap SIGTERM; trap ERR; trap EXIT"$'\n'
    output+="shopt -s expand_aliases"$'\n'
    output+="set -o histexpand -o monitor -o notify"$'\n'
    # TODO: as we disable the exit trap, we do not clean up the files.
    # We can clean them here during the export. We list all vt-* and we list the running PIDs
    # we can clean everything that is not in the list of running PIDs
  fi

  echo "${output}"
}
