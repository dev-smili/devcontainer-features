#!/bin/sh
set -eu

SHARE_DIR="/usr/local/share/github-cli"
PERSIST_ROOT="/dc"
PERSIST_DIR="${PERSIST_ROOT}/gh"
CONFIG_FILE="${SHARE_DIR}/config.env"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

if [ "${PERSIST:-true}" != "true" ]; then
    echo "GitHub CLI persistence disabled; keeping container-local config."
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

mkdir -p "${HOME}/.config"
GH_HOME_DIR="${HOME}/.config/gh"

if [ -L "$GH_HOME_DIR" ]; then
    if [ "$(readlink "$GH_HOME_DIR")" != "$PERSIST_DIR" ]; then
        rm -f "$GH_HOME_DIR"
        ln -s "$PERSIST_DIR" "$GH_HOME_DIR"
    fi
else
    if [ -d "$GH_HOME_DIR" ]; then
        for item in "$GH_HOME_DIR"/* "$GH_HOME_DIR"/.[!.]* "$GH_HOME_DIR"/..?*; do
            [ -e "$item" ] || continue
            base="$(basename "$item")"
            if [ ! -e "${PERSIST_DIR}/${base}" ]; then
                cp -a "$item" "${PERSIST_DIR}/"
            fi
        done
        rm -rf "$GH_HOME_DIR"
    elif [ -e "$GH_HOME_DIR" ]; then
        rm -f "$GH_HOME_DIR"
    fi
    ln -s "$PERSIST_DIR" "$GH_HOME_DIR"
fi
