#!/bin/bash
set -e

source dev-container-features-test-lib

EXPECTED_SCRIPT="$HOME/.integrated-browser-mcp/mcp-server.mjs"

check "~/.claude.json is a regular file (not symlinked to /dc)" bash -c '
  [ -f "$HOME/.claude.json" ] && [ ! -L "$HOME/.claude.json" ]
'
check "~/.claude.json configures integrated-browser-mcp" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "node" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.claude.json")" = "'"$EXPECTED_SCRIPT"'" ]
'
check "~/.gemini is not symlinked to /dc/gemini" bash -c '[ ! -L "$HOME/.gemini" ]'
check "~/.gemini/config/mcp_config.json configures integrated-browser-mcp" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "node" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.gemini/config/mcp_config.json")" = "'"$EXPECTED_SCRIPT"'" ]
'

reportResults
