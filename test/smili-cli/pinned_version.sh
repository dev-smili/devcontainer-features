#!/bin/bash
set -e

source dev-container-features-test-lib

check "smili binary is installed" command -v smili
check "smili pinned version matches 3.0.0" bash -c 'smili --version | grep -q "3\.0\.0"'

reportResults
