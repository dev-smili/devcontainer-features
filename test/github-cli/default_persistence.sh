#!/bin/bash
set -e

source dev-container-features-test-lib

check "gh binary is installed" command -v gh
check "gh version runs" gh --version
check "~/.config/gh symlink points to /dc/gh" bash -c '[ "$(readlink "$HOME/.config/gh")" = "/dc/gh" ]'
check "GH_CONFIG_DIR is exported in login shell" bash -lc 'test "$GH_CONFIG_DIR" = "/dc/gh"'
check "~/.gitconfig symlink points to /dc/git/gitconfig" bash -c '[ "$(readlink "$HOME/.gitconfig")" = "/dc/git/gitconfig" ]'
check "persisted gitconfig file exists" test -f "/dc/git/gitconfig"
check "GIT_CONFIG_GLOBAL is exported in login shell" bash -lc 'test "$GIT_CONFIG_GLOBAL" = "/dc/git/gitconfig"'
check "git config --global writes to persisted gitconfig" bash -lc '
    git config --global user.name "Dev Container Test"
    git config --global user.email "test@example.com"
    grep -q "Dev Container Test" /dc/git/gitconfig && grep -q "test@example.com" /dc/git/gitconfig
'
check "~/.gitconfig remains a symlink after git config --global" bash -c '[ "$(readlink "$HOME/.gitconfig")" = "/dc/git/gitconfig" ]'

reportResults
