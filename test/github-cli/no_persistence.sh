#!/bin/bash
set -e

source dev-container-features-test-lib

check "gh binary is installed" command -v gh
check "gh version runs" gh --version
check "~/.config/gh is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.config/gh" ]'
check "GH_CONFIG_DIR is unset when persist=false" bash -lc 'test -z "${GH_CONFIG_DIR:-}"'
check "~/.gitconfig is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.gitconfig" ]'
check "GIT_CONFIG_GLOBAL is unset when persist=false" bash -lc 'test -z "${GIT_CONFIG_GLOBAL:-}"'

reportResults
