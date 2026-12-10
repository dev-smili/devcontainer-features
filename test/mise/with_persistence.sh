#!/bin/bash
set -e

source dev-container-features-test-lib

check "mise binary is installed" command -v mise
check "mise version runs" mise --version
check "~/.local/share/mise symlink points to /dc/mise/data" bash -c '[ "$(readlink "$HOME/.local/share/mise")" = "/dc/mise/data" ]'
check "~/.config/mise symlink points to /dc/mise/config" bash -c '[ "$(readlink "$HOME/.config/mise")" = "/dc/mise/config" ]'
check "~/.cache/mise symlink points to /dc/mise/cache" bash -c '[ "$(readlink "$HOME/.cache/mise")" = "/dc/mise/cache" ]'
check "~/.local/state/mise symlink points to /dc/mise/state" bash -c '[ "$(readlink "$HOME/.local/state/mise")" = "/dc/mise/state" ]'
check "MISE_DATA_DIR is exported in login shell" bash -lc 'test "$MISE_DATA_DIR" = "/dc/mise/data"'
check "MISE_CONFIG_DIR is exported in login shell" bash -lc 'test "$MISE_CONFIG_DIR" = "/dc/mise/config"'
check "MISE_CACHE_DIR is exported in login shell" bash -lc 'test "$MISE_CACHE_DIR" = "/dc/mise/cache"'
check "MISE_STATE_DIR is exported in login shell" bash -lc 'test "$MISE_STATE_DIR" = "/dc/mise/state"'
check "mise shims are on PATH in login shell" bash -lc 'case ":$PATH:" in *":/dc/mise/data/shims:"*) true ;; *) false ;; esac'
check "mise activates in interactive bash shell" bash -c 'TERM=dumb bash -ic '\''[ "$(type -t mise)" = "function" ]'\'' 2>/dev/null'

reportResults
