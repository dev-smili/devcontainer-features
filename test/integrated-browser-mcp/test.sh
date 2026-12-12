#!/bin/bash
set -e

source dev-container-features-test-lib

EXPECTED_SCRIPT="$HOME/.integrated-browser-mcp/mcp-server.mjs"

check "jq is installed" command -v jq
check "post-create.sh is installed and executable" test -x /usr/local/share/integrated-browser-mcp/post-create.sh

check "~/.claude.json exists" test -f "$HOME/.claude.json"
check "~/.claude.json has 0600 permissions" bash -c '[ "$(stat -c "%a" "$HOME/.claude.json")" = "600" ]'
check "~/.claude.json configures integrated-browser-mcp command" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "node" ]
'
check "~/.claude.json configures integrated-browser-mcp args" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.claude.json")" = "'"$EXPECTED_SCRIPT"'" ]
'

check "~/.gemini/config/mcp_config.json exists" test -f "$HOME/.gemini/config/mcp_config.json"
check "~/.gemini/config/mcp_config.json has 0600 permissions" bash -c '[ "$(stat -c "%a" "$HOME/.gemini/config/mcp_config.json")" = "600" ]'
check "~/.gemini/config/mcp_config.json configures integrated-browser-mcp command" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "node" ]
'
check "~/.gemini/config/mcp_config.json configures integrated-browser-mcp args" bash -c '
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].args[0]" "$HOME/.gemini/config/mcp_config.json")" = "'"$EXPECTED_SCRIPT"'" ]
'

check "post-create.sh merges without clobbering existing keys or other MCP servers" bash -c '
  printf "{\"theme\":\"dark\",\"mcpServers\":{\"other\":{\"command\":\"npx\"}}}\n" > "$HOME/.claude.json"
  : > "$HOME/.gemini/config/mcp_config.json"
  /usr/local/share/integrated-browser-mcp/post-create.sh
  [ "$(jq -r ".theme" "$HOME/.claude.json")" = "dark" ]
  [ "$(jq -r ".mcpServers.other.command" "$HOME/.claude.json")" = "npx" ]
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "node" ]
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "node" ]
'

check "post-create.sh does not overwrite an existing integrated-browser-mcp entry" bash -c '
  printf "{\"mcpServers\":{\"integrated-browser-mcp\":{\"command\":\"/custom/node\",\"args\":[\"/custom/server.mjs\"]}}}\n" > "$HOME/.claude.json"
  printf "{\"mcpServers\":{\"integrated-browser-mcp\":{\"command\":\"/custom/node\",\"args\":[\"/custom/server.mjs\"]}}}\n" > "$HOME/.gemini/config/mcp_config.json"
  /usr/local/share/integrated-browser-mcp/post-create.sh
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.claude.json")" = "/custom/node" ]
  [ "$(jq -r ".mcpServers[\"integrated-browser-mcp\"].command" "$HOME/.gemini/config/mcp_config.json")" = "/custom/node" ]
'

check "post-create.sh leaves invalid JSON files untouched" bash -c '
  printf "not valid json\n" > "$HOME/.claude.json"
  /usr/local/share/integrated-browser-mcp/post-create.sh
  [ "$(cat "$HOME/.claude.json")" = "not valid json" ]
'

reportResults
