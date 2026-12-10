#!/bin/bash
set -e

source dev-container-features-test-lib

check "codex binary is installed" command -v codex
check "codex version runs" codex --version
check "~/.codex symlink points to /dc/codex" bash -c '[ "$(readlink "$HOME/.codex")" = "/dc/codex" ]'
check "CODEX_HOME is exported in login shell" bash -lc 'test "$CODEX_HOME" = "/dc/codex"'

reportResults
