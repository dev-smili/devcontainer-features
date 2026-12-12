#!/bin/bash
set -e

source dev-container-features-test-lib

check "~/.gemini/config/mcp_config.json is configured" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "node" ]
'
check "~/.claude.json is not created" bash -c '[ ! -e "$HOME/.claude.json" ]'

reportResults
