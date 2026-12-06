#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "gem shortcut is installed" test -x /usr/local/bin/gem
check "gem shortcut wraps --dangerously-skip-permissions" grep -q -- "--dangerously-skip-permissions" /usr/local/bin/gem
check "gem help runs" gem --help

reportResults
