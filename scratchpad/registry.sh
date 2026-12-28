#!/usr/bin/env bash
# shellcheck disable=SC1091
export VALET_CONFIG_WARNING_ON_UNEXPECTED_EXIT=false
export VALET_CONFIG_LOG_PATTERN="<colorFaded>[<processName>{04s}:pid>{04s}:<subshell>{1s}](<pid>{05d}) <colorFaded>line <line>{-4s}<colorDefault> <levelColor><level>{-4s} <colorDefault> <message>"
export VALET_LOG_LEVEL="debug"

# shellcheck disable=SC1090
source "$(valet --source)"
include oci

oci::registryLogin "${VALET_REGISTRY_URL}" username="${VALET_REGISTRY_USERNAME}" password="${VALET_REGISTRY_PASSWORD}"
oci::registryPushDirectory "./extras" "jcaillon/jcaillon:latest"
oci::registryPullDirectory "jcaillon/jcaillon:latest" path="${HOME}/Downloads/oci" noUntar=false noOverride=false
