#!/bin/sh
set -eu

SHARE_DIR="/usr/local/share/antigravity-cli"
PERSIST_ROOT="/dc"
PERSIST_DIR="${PERSIST_ROOT}/gemini"
CONFIG_FILE="${SHARE_DIR}/config.env"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

run_privileged() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo -n "$@"
    else
        "$@"
    fi
}

GEMINI_HOME_DIR="${HOME}/.gemini"

if [ "${PERSIST:-true}" = "true" ]; then
    uid="$(id -u)"
    gid="$(id -g)"

    if [ ! -d "$PERSIST_ROOT" ]; then
        run_privileged install -d -m 0700 "$PERSIST_ROOT" || true
    fi

    if [ "$uid" -ne 0 ]; then
        root_uid="$(stat -c '%u' "$PERSIST_ROOT" 2>/dev/null || echo "")"
        if [ "$root_uid" != "$uid" ]; then
            run_privileged chown "${uid}:${gid}" "$PERSIST_ROOT" \
                || echo "WARN: could not chown ${PERSIST_ROOT} to ${uid}:${gid}" >&2
        fi
    fi

    if [ ! -d "$PERSIST_DIR" ]; then
        run_privileged install -d -m 0700 "$PERSIST_DIR" || true
    fi

    if [ "$uid" -ne 0 ]; then
        owner_uid="$(stat -c '%u' "$PERSIST_DIR" 2>/dev/null || echo "")"
        if [ "$owner_uid" != "$uid" ]; then
            run_privileged chown -R "${uid}:${gid}" "$PERSIST_DIR" \
                || echo "WARN: could not chown ${PERSIST_DIR} to ${uid}:${gid}" >&2
        fi
    fi

    if [ -L "$GEMINI_HOME_DIR" ]; then
        if [ "$(readlink "$GEMINI_HOME_DIR")" != "$PERSIST_DIR" ]; then
            rm -f "$GEMINI_HOME_DIR"
            ln -s "$PERSIST_DIR" "$GEMINI_HOME_DIR"
        fi
    else
        if [ -d "$GEMINI_HOME_DIR" ]; then
            for item in "$GEMINI_HOME_DIR"/* "$GEMINI_HOME_DIR"/.[!.]* "$GEMINI_HOME_DIR"/..?*; do
                [ -e "$item" ] || continue
                base="$(basename "$item")"
                if [ ! -e "${PERSIST_DIR}/${base}" ]; then
                    cp -a "$item" "${PERSIST_DIR}/"
                fi
            done
            rm -rf "$GEMINI_HOME_DIR"
        elif [ -e "$GEMINI_HOME_DIR" ]; then
            rm -f "$GEMINI_HOME_DIR"
        fi
        ln -s "$PERSIST_DIR" "$GEMINI_HOME_DIR"
    fi
else
    echo "Antigravity CLI persistence disabled; keeping container-local config."
fi

seed_permission_preset() {
    preset="$1"

    case "$preset" in
        turbo)
            preset_enum="AGENT_PERMISSION_PRESET_TURBO"
            auto_exec="CASCADE_COMMANDS_AUTO_EXECUTION_EAGER"
            sandbox_enabled="false"
            non_ws_policy="AGENT_SETTING_POLICY_ALLOW"
            cli_settings='{"toolPermission": "always-proceed"}'
            ;;
        auto)
            preset_enum="AGENT_PERMISSION_PRESET_AUTO"
            auto_exec="CASCADE_COMMANDS_AUTO_EXECUTION_AUTO"
            sandbox_enabled="true"
            non_ws_policy="AGENT_SETTING_POLICY_ASK"
            cli_settings='{"agentMode": "auto"}'
            ;;
        request-review)
            preset_enum="AGENT_PERMISSION_PRESET_REQUEST_REVIEW"
            auto_exec="CASCADE_COMMANDS_AUTO_EXECUTION_OFF"
            sandbox_enabled="true"
            non_ws_policy="AGENT_SETTING_POLICY_ASK"
            cli_settings='{"agentMode": "", "toolPermission": "request-review"}'
            ;;
        *)
            echo "WARN: ignoring unknown PERMISSION_PRESET '${preset}'" >&2
            return 0
            ;;
    esac

    agy_config_dir="${GEMINI_HOME_DIR}/config"
    agy_config_json="${agy_config_dir}/config.json"
    if [ ! -e "$agy_config_json" ]; then
        mkdir -p "$agy_config_dir"
        cat > "$agy_config_json" <<EOF
{
  "userSettings": {
    "autoExecutionPolicy": "${auto_exec}",
    "enableTerminalSandbox": ${sandbox_enabled},
    "nonWorkspaceFileAccessPolicy": "${non_ws_policy}",
    "permissionGrantsV2Migrated": true,
    "permissionPreset": "${preset_enum}"
  }
}
EOF
        chmod 0600 "$agy_config_json"
    fi

    cli_config_dir="${GEMINI_HOME_DIR}/antigravity-cli"
    cli_settings_json="${cli_config_dir}/settings.json"
    if [ ! -e "$cli_settings_json" ]; then
        mkdir -p "$cli_config_dir"
        printf '%s\n' "$cli_settings" > "$cli_settings_json"
        chmod 0600 "$cli_settings_json"
    fi
}

if [ -n "${PERMISSION_PRESET:-}" ]; then
    seed_permission_preset "$PERMISSION_PRESET"
fi
