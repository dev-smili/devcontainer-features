#!/bin/bash
set -e

source dev-container-features-test-lib

check "agy binary is installed" command -v agy
check "~/.gemini is not symlinked when persist=false" bash -c '[ ! -L "$HOME/.gemini" ]'
check "config.json is seeded locally" test -f "$HOME/.gemini/config/config.json"
check "config.json sets auto preset" grep -q '"permissionPreset": "AGENT_PERMISSION_PRESET_AUTO"' "$HOME/.gemini/config/config.json"
check "config.json enables terminal sandbox" grep -q '"enableTerminalSandbox": true' "$HOME/.gemini/config/config.json"
check "cli settings.json is seeded locally" test -f "$HOME/.gemini/antigravity-cli/settings.json"
check "cli settings.json sets auto agentMode" grep -q '"agentMode": "auto"' "$HOME/.gemini/antigravity-cli/settings.json"

reportResults
