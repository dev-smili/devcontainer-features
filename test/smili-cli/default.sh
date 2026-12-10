#!/bin/bash
set -e

source dev-container-features-test-lib

check "smili binary is installed" command -v smili
check "smili version runs" smili --version
check "smili help runs" smili --help

reportResults
