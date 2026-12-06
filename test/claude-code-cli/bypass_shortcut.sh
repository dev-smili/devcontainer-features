#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "cc shortcut is installed" test -x /usr/local/bin/cc
check "cc shortcut wraps --dangerously-skip-permissions" grep -q -- "--dangerously-skip-permissions" /usr/local/bin/cc
check "cc version runs" cc --version

reportResults
