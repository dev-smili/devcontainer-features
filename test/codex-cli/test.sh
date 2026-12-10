#!/bin/bash
set -e

source dev-container-features-test-lib

check "codex binary is installed" command -v codex
check "codex version runs" codex --version
check "cx shortcut is not installed by default" bash -c '[ ! -e /usr/local/bin/cx ]'
check "codex config symlink exists" test -L "$HOME/.codex"
check "codex config points to /dc/codex" bash -c '[ "$(readlink "$HOME/.codex")" = "/dc/codex" ]'
check "CODEX_HOME is set in login shell" bash -lc 'test "$CODEX_HOME" = "/dc/codex"'

reportResults
