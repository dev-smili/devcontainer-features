#!/bin/sh
set -eu

SHARE_DIR="/usr/local/share/mise"
PERSIST_ROOT="/dc"
PERSIST_DIR="${PERSIST_ROOT}/mise"
CONFIG_FILE="${SHARE_DIR}/config.env"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

if [ "${PERSIST:-false}" != "true" ]; then
    echo "mise persistence disabled; keeping container-local config."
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

ensure_owned_dir() {
    dir="$1"
    if [ ! -d "$dir" ]; then
        run_privileged install -d -m 0700 "$dir" || true
    fi
    if [ "$uid" -ne 0 ]; then
        owner_uid="$(stat -c '%u' "$dir" 2>/dev/null || echo "")"
        if [ "$owner_uid" != "$uid" ]; then
            run_privileged chown -R "${uid}:${gid}" "$dir" \
                || echo "WARN: could not chown ${dir} to ${uid}:${gid}" >&2
        fi
    fi
}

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

ensure_owned_dir "$PERSIST_DIR"

link_dir() {
    persist_path="$1"
    home_path="$2"

    ensure_owned_dir "$persist_path"
    mkdir -p "$(dirname "$home_path")"

    if [ -L "$home_path" ]; then
        if [ "$(readlink "$home_path")" != "$persist_path" ]; then
            rm -f "$home_path"
            ln -s "$persist_path" "$home_path"
        fi
    else
        if [ -d "$home_path" ]; then
            for item in "$home_path"/* "$home_path"/.[!.]* "$home_path"/..?*; do
                [ -e "$item" ] || continue
                base="$(basename "$item")"
                if [ ! -e "${persist_path}/${base}" ]; then
                    cp -a "$item" "${persist_path}/"
                fi
            done
            rm -rf "$home_path"
        elif [ -e "$home_path" ]; then
            rm -f "$home_path"
        fi
        ln -s "$persist_path" "$home_path"
    fi
}

link_dir "${PERSIST_DIR}/data" "${HOME}/.local/share/mise"
link_dir "${PERSIST_DIR}/config" "${HOME}/.config/mise"
link_dir "${PERSIST_DIR}/cache" "${HOME}/.cache/mise"
link_dir "${PERSIST_DIR}/state" "${HOME}/.local/state/mise"
