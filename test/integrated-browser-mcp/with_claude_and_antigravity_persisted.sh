#!/bin/bash
set -e

source dev-container-features-test-lib

EXPECTED_SCRIPT="$HOME/.integrated-browser-mcp/mcp-server.mjs"

check "~/.claude.json symlink still points to /dc/claude/.claude.json" bash -c '
  [ -L "$HOME/.claude.json" ] && [ "$(readlink "$HOME/.claude.json")" = "/dc/claude/.claude.json" ]
'
check "/dc/claude/.claude.json configures integrated-browser-mcp" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" /dc/claude/.claude.json)" = "node" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" /dc/claude/.claude.json)" = "'"$EXPECTED_SCRIPT"'" ]
'
check "~/.claude.json reads the same integrated-browser-mcp entry through symlink" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.claude.json")" = "'"$EXPECTED_SCRIPT"'" ]
'

check "~/.gemini symlink still points to /dc/gemini" bash -c '
  [ -L "$HOME/.gemini" ] && [ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]
'
check "/dc/gemini/config/mcp_config.json configures integrated-browser-mcp" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" /dc/gemini/config/mcp_config.json)" = "node" ] &&
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" /dc/gemini/config/mcp_config.json)" = "'"$EXPECTED_SCRIPT"'" ]
'

check "re-running post-create.sh preserves symlink and merges into /dc/claude/.claude.json" bash -c '
  printf "{\"oauthAccount\":{\"email\":\"test@example.com\"}}\n" > /dc/claude/.claude.json
  /usr/local/share/integrated-browser-mcp/post-create.sh
  [ -L "$HOME/.claude.json" ]
  [ "$(readlink "$HOME/.claude.json")" = "/dc/claude/.claude.json" ]
  [ "$(jq -r ".oauthAccount.email" /dc/claude/.claude.json)" = "test@example.com" ]
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" /dc/claude/.claude.json)" = "node" ]
'

reportResults
