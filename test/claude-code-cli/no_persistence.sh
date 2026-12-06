#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "claude version runs" claude --version
check "~/.claude is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.claude" ]'
check "~/.claude.json is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.claude.json" ]'
check "CLAUDE_CONFIG_DIR is unset when persist=false" bash -lc 'test -z "${CLAUDE_CONFIG_DIR:-}"'

reportResults
