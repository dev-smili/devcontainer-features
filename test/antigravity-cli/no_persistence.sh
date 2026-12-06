#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "agy help runs" agy --help
check "~/.gemini is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.gemini" ]'

reportResults
