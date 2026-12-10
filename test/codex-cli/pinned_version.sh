#!/bin/bash
set -e

source dev-container-features-test-lib

check "codex binary is installed" command -v codex
check "codex pinned version matches 0.175.0" bash -c 'codex --version | grep -q "0\.175\.0"'

reportResults
