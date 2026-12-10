#!/bin/bash
set -e

source dev-container-features-test-lib

check "mise binary is installed" command -v mise
check "mise pinned version matches 2026.12.6" bash -c 'mise --version | grep -q "2026\.12\.6"'

reportResults
