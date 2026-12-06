#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "agy help runs" agy --help
check "~/.gemini symlink points to /dc/gemini" bash -c '[ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]'

reportResults
