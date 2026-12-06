#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "claude version runs" claude --version
check "cc shortcut is not installed by default" bash -c '[ ! -e /usr/local/bin/cc ]'
check "claude config symlink exists" test -L "$HOME/.claude"
check "claude config points to /dc/claude" bash -c '[ "$(readlink "$HOME/.claude")" = "/dc/claude" ]'
check "claude.json symlink exists" test -L "$HOME/.claude.json"
check "CLAUDE_CONFIG_DIR is set in login shell" bash -lc 'test "$CLAUDE_CONFIG_DIR" = "/dc/claude"'

reportResults
