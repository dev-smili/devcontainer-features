#!/bin/bash
set -e

source dev-container-features-test-lib

check "claude binary is installed" command -v claude
check "agy binary is installed" command -v agy
check "codex binary is installed" command -v codex
check "gh binary is installed" command -v gh
check "smili binary is installed" command -v smili
check "mise binary is installed" command -v mise
check "/dc is a single unified mount point" bash -c '[ "$(grep -c " /dc " /proc/mounts)" -eq 1 ] && [ "$(grep -c " /dc/" /proc/mounts)" -eq 0 ]'
check "~/.claude symlink points to /dc/claude" bash -c '[ "$(readlink "$HOME/.claude")" = "/dc/claude" ]'
check "~/.claude.json symlink points to /dc/claude/.claude.json" bash -c '[ "$(readlink "$HOME/.claude.json")" = "/dc/claude/.claude.json" ]'
check "/dc/claude/.claude.json configures integrated-browser-mcp" bash -c '[ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" /dc/claude/.claude.json)" = "node" ]'
check "~/.gemini symlink points to /dc/gemini" bash -c '[ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]'
check "/dc/gemini/config/mcp_config.json configures integrated-browser-mcp" bash -c '[ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" /dc/gemini/config/mcp_config.json)" = "node" ]'
check "~/.codex symlink points to /dc/codex" bash -c '[ "$(readlink "$HOME/.codex")" = "/dc/codex" ]'
check "~/.config/gh symlink points to /dc/gh" bash -c '[ "$(readlink "$HOME/.config/gh")" = "/dc/gh" ]'
check "~/.gitconfig symlink points to /dc/git/gitconfig" bash -c '[ "$(readlink "$HOME/.gitconfig")" = "/dc/git/gitconfig" ]'
check "~/.local/share/mise symlink points to /dc/mise/data" bash -c '[ "$(readlink "$HOME/.local/share/mise")" = "/dc/mise/data" ]'
check "~/.config/mise symlink points to /dc/mise/config" bash -c '[ "$(readlink "$HOME/.config/mise")" = "/dc/mise/config" ]'
check "~/.cache/mise symlink points to /dc/mise/cache" bash -c '[ "$(readlink "$HOME/.cache/mise")" = "/dc/mise/cache" ]'
check "~/.local/state/mise symlink points to /dc/mise/state" bash -c '[ "$(readlink "$HOME/.local/state/mise")" = "/dc/mise/state" ]'

reportResults
