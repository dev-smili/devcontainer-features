#!/bin/bash
set -e

source dev-container-features-test-lib

check "gh binary is installed" command -v gh
check "gh pinned version matches 2.106.1" bash -c 'gh --version | grep -q "2\.106\.1"'

reportResults
