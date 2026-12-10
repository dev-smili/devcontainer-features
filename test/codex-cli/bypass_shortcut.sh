#!/bin/bash
set -e

source dev-container-features-test-lib

check "codex binary is installed" command -v codex
check "cx shortcut is installed" test -x /usr/local/bin/cx
check "cx shortcut wraps --yolo" grep -q -- "--yolo" /usr/local/bin/cx
check "cx version runs" cx --version

reportResults
