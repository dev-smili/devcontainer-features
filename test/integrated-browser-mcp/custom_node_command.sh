#!/bin/bash
set -e

source dev-container-features-test-lib

EXPECTED_NODE="/usr/local/share/nvm/current/bin/node"
EXPECTED_SCRIPT="$HOME/.integrated-browser-mcp/mcp-server.mjs"

check "~/.claude.json uses custom nodeCommand" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "'"$EXPECTED_NODE"'" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.claude.json")" = "'"$EXPECTED_SCRIPT"'" ]
'
check "~/.gemini/config/mcp_config.json uses custom nodeCommand" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "'"$EXPECTED_NODE"'" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.gemini/config/mcp_config.json")" = "'"$EXPECTED_SCRIPT"'" ]
'

reportResults
