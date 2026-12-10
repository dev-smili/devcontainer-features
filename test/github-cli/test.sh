#!/bin/bash
set -e

source dev-container-features-test-lib

check "gh binary is installed" command -v gh
check "gh version runs" gh --version
check "gh config symlink exists" test -L "$HOME/.config/gh"
check "gh config points to /dc/gh" bash -c '[ "$(readlink "$HOME/.config/gh")" = "/dc/gh" ]'
check "GH_CONFIG_DIR is set in login shell" bash -lc 'test "$GH_CONFIG_DIR" = "/dc/gh"'
check "gitconfig symlink exists" test -L "$HOME/.gitconfig"
check "gitconfig points to /dc/git/gitconfig" bash -c '[ "$(readlink "$HOME/.gitconfig")" = "/dc/git/gitconfig" ]'
check "persisted gitconfig file exists" test -f "/dc/git/gitconfig"
check "GIT_CONFIG_GLOBAL is set in login shell" bash -lc 'test "$GIT_CONFIG_GLOBAL" = "/dc/git/gitconfig"'

reportResults
