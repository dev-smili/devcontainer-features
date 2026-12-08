#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "agy binary is installed" command -v agy
check "gh binary is installed" command -v gh
check "~/.claude symlink points to /dc/claude" bash -c '[ "$(readlink "$HOME/.claude")" = "/dc/claude" ]'
check "~/.gemini symlink points to /dc/gemini" bash -c '[ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]'
check "~/.config/gh symlink points to /dc/gh" bash -c '[ "$(readlink "$HOME/.config/gh")" = "/dc/gh" ]'

reportResults
