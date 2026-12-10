#!/bin/bash
set -e

source dev-container-features-test-lib

check "codex binary is installed" command -v codex
check "codex version runs" codex --version
check "~/.codex is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.codex" ]'
check "CODEX_HOME is unset when persist=false" bash -lc 'test -z "${CODEX_HOME:-}"'

reportResults
