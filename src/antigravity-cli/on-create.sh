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

if [ "${PERSIST:-true}" != "true" ]; then
    echo "Antigravity CLI persistence disabled; keeping container-local config."
    exit 0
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

GEMINI_HOME_DIR="${HOME}/.gemini"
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
