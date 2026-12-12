#!/bin/bash
set -e

source dev-container-features-test-lib

check "~/.claude.json is configured" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "node" ]
'
check "~/.gemini/config/mcp_config.json is not created" bash -c '[ ! -e "$HOME/.gemini/config/mcp_config.json" ]'

reportResults
