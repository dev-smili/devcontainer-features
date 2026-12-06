#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "claude version runs" claude --version
check "~/.claude symlink points to /dc/claude" bash -c '[ "$(readlink "$HOME/.claude")" = "/dc/claude" ]'
check "~/.claude.json symlink points to /dc/claude/.claude.json" bash -c '[ "$(readlink "$HOME/.claude.json")" = "/dc/claude/.claude.json" ]'
check "CLAUDE_CONFIG_DIR is exported in login shell" bash -lc 'test "$CLAUDE_CONFIG_DIR" = "/dc/claude"'

reportResults
