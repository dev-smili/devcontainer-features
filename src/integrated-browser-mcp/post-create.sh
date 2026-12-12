#!/bin/sh
set -eu

SHARE_DIR="/usr/local/share/integrated-browser-mcp"
CONFIG_FILE="${SHARE_DIR}/config.env"
SERVER_NAME="integrated-browser-mcp"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

CONFIGURE_CLAUDE="${CONFIGURE_CLAUDE:-true}"
CONFIGURE_ANTIGRAVITY="${CONFIGURE_ANTIGRAVITY:-true}"
NODE_COMMAND="${NODE_COMMAND:-node}"

if [ -z "$NODE_COMMAND" ]; then
    NODE_COMMAND="node"
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "ERROR: jq is required by integrated-browser-mcp post-create.sh." >&2
    exit 1
fi

SERVER_SCRIPT="${HOME}/.integrated-browser-mcp/mcp-server.mjs"

resolve_target_path() {
    target="$1"
    if [ -L "$target" ]; then
        resolved="$(readlink -f "$target" 2>/dev/null || readlink "$target" 2>/dev/null || true)"
        if [ -n "$resolved" ]; then
            case "$resolved" in
                /*) target="$resolved" ;;
                *) target="$(dirname "$target")/${resolved}" ;;
            esac
        fi
    fi
    printf '%s\n' "$target"
}

merge_mcp_config() {
    raw_target="$1"
    target="$(resolve_target_path "$raw_target")"
    target_dir="$(dirname "$target")"

    mkdir -p "$target_dir"

    is_empty=false
    if [ ! -e "$target" ] || [ ! -s "$target" ]; then
        is_empty=true
    elif [ -z "$(tr -d '[:space:]' < "$target")" ]; then
        is_empty=true
    fi

    if [ "$is_empty" = "false" ]; then
        if ! jq -e 'type == "object"' "$target" >/dev/null 2>&1; then
            echo "WARN: ${target} is not a valid JSON object; leaving untouched." >&2
            return 0
        fi

        if jq -e --arg name "$SERVER_NAME" '(.mcpServers | type == "object") and (.mcpServers | has($name))' "$target" >/dev/null 2>&1; then
            return 0
        fi
    fi

    tmp_file="${target_dir}/.$(basename "$target").tmp.$$"
    jq_filter='.mcpServers = ((if (.mcpServers | type) == "object" then .mcpServers else {} end) + {($name): {command: $cmd, args: [$script]}})'

    if [ "$is_empty" = "true" ]; then
        if ! printf '{}\n' | jq \
            --arg name "$SERVER_NAME" \
            --arg cmd "$NODE_COMMAND" \
            --arg script "$SERVER_SCRIPT" \
            "$jq_filter" > "$tmp_file"; then
            rm -f "$tmp_file"
            return 1
        fi
    else
        if ! jq \
            --arg name "$SERVER_NAME" \
            --arg cmd "$NODE_COMMAND" \
            --arg script "$SERVER_SCRIPT" \
            "$jq_filter" "$target" > "$tmp_file"; then
            rm -f "$tmp_file"
            return 1
        fi
    fi

    chmod 0600 "$tmp_file"
    mv "$tmp_file" "$target"
}

if [ "$CONFIGURE_CLAUDE" = "true" ]; then
    # Source claude-code-cli profile script in case postCreateCommand runs in a non-login shell.
    if [ -z "${CLAUDE_CONFIG_DIR:-}" ] && [ -f /etc/profile.d/00-claude-code-cli.sh ]; then
        # shellcheck disable=SC1091
        . /etc/profile.d/00-claude-code-cli.sh
    fi

    if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
        CLAUDE_JSON="${CLAUDE_CONFIG_DIR}/.claude.json"
    else
        CLAUDE_JSON="${HOME}/.claude.json"
    fi

    merge_mcp_config "$CLAUDE_JSON"
fi

if [ "$CONFIGURE_ANTIGRAVITY" = "true" ]; then
    ANTIGRAVITY_MCP_JSON="${HOME}/.gemini/config/mcp_config.json"
    merge_mcp_config "$ANTIGRAVITY_MCP_JSON"
fi
