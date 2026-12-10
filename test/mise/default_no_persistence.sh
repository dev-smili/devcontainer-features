#!/bin/bash
set -e

source dev-container-features-test-lib

check "mise binary is installed" command -v mise
check "mise version runs" mise --version
check "~/.local/share/mise is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.local/share/mise" ]'
check "~/.config/mise is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.config/mise" ]'
check "~/.cache/mise is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.cache/mise" ]'
check "~/.local/state/mise is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.local/state/mise" ]'
check "MISE_DATA_DIR is unset when persist=false" bash -lc 'test -z "${MISE_DATA_DIR:-}"'
check "MISE_CONFIG_DIR is unset when persist=false" bash -lc 'test -z "${MISE_CONFIG_DIR:-}"'
check "MISE_CACHE_DIR is unset when persist=false" bash -lc 'test -z "${MISE_CACHE_DIR:-}"'
check "MISE_STATE_DIR is unset when persist=false" bash -lc 'test -z "${MISE_STATE_DIR:-}"'
check "default mise shims are on PATH in login shell" bash -lc 'case ":$PATH:" in *":$HOME/.local/share/mise/shims:"*) true ;; *) false ;; esac'
check "mise activates in interactive bash shell" bash -c 'TERM=dumb bash -ic '\''[ "$(type -t mise)" = "function" ]'\'' 2>/dev/null'

reportResults
