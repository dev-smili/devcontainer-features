#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "agy help runs" agy --help
check "gem shortcut is not installed by default" bash -c '[ ! -e /usr/local/bin/gem ]'
check "gemini config symlink exists" test -L "$HOME/.gemini"
check "gemini config points to /dc/gemini" bash -c '[ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]'
check "config.json is not seeded by default" bash -c '[ ! -e "$HOME/.gemini/config/config.json" ]'
check "cli settings.json is not seeded by default" bash -c '[ ! -e "$HOME/.gemini/antigravity-cli/settings.json" ]'

reportResults
