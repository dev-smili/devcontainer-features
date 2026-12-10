#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "~/.gemini symlink points to /dc/gemini" bash -c '[ "$(readlink "$HOME/.gemini")" = "/dc/gemini" ]'
check "config.json is seeded" test -f "$HOME/.gemini/config/config.json"
check "config.json has 0600 permissions" bash -c '[ "$(stat -c "%a" "$HOME/.gemini/config/config.json")" = "600" ]'
check "config.json sets turbo preset" grep -q '"permissionPreset": "AGENT_PERMISSION_PRESET_TURBO"' "$HOME/.gemini/config/config.json"
check "config.json disables terminal sandbox" grep -q '"enableTerminalSandbox": false' "$HOME/.gemini/config/config.json"
check "config.json sets eager auto execution" grep -q '"autoExecutionPolicy": "CASCADE_COMMANDS_AUTO_EXECUTION_EAGER"' "$HOME/.gemini/config/config.json"
check "config.json allows non-workspace file access" grep -q '"nonWorkspaceFileAccessPolicy": "AGENT_SETTING_POLICY_ALLOW"' "$HOME/.gemini/config/config.json"
check "cli settings.json is seeded" test -f "$HOME/.gemini/antigravity-cli/settings.json"
check "cli settings.json has 0600 permissions" bash -c '[ "$(stat -c "%a" "$HOME/.gemini/antigravity-cli/settings.json")" = "600" ]'
check "cli settings.json sets always-proceed" grep -q '"toolPermission": "always-proceed"' "$HOME/.gemini/antigravity-cli/settings.json"

# Verify re-running on-create.sh does not overwrite existing user config
check "on-create.sh does not overwrite existing config files" bash -c '
  printf "{\"custom\": true}\n" > "$HOME/.gemini/config/config.json"
  printf "{\"custom\": true}\n" > "$HOME/.gemini/antigravity-cli/settings.json"
  /usr/local/share/antigravity-cli/on-create.sh
  grep -q "\"custom\": true" "$HOME/.gemini/config/config.json"
  grep -q "\"custom\": true" "$HOME/.gemini/antigravity-cli/settings.json"
'

reportResults
