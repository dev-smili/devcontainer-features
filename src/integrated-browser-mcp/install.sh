#!/bin/sh
set -eu

FEATURE_ID="integrated-browser-mcp"
SHARE_DIR="/usr/local/share/${FEATURE_ID}"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

CONFIGURECLAUDE="${CONFIGURECLAUDE:-true}"
CONFIGUREANTIGRAVITY="${CONFIGUREANTIGRAVITY:-true}"
NODECOMMAND="${NODECOMMAND:-node}"

if [ -z "$NODECOMMAND" ]; then
    NODECOMMAND="node"
fi

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: ${FEATURE_ID} install.sh must run as root." >&2
    exit 1
fi

case "$NODECOMMAND" in
    *[!A-Za-z0-9._/@:+-]*)
        echo "ERROR: Invalid nodeCommand '${NODECOMMAND}'. Must be a command name or executable path without spaces or shell metacharacters." >&2
        exit 1
        ;;
esac

install_packages() {
    if command -v apt-get >/dev/null 2>&1; then
        export DEBIAN_FRONTEND=noninteractive
        apt-get update -y
        apt-get install -y --no-install-recommends "$@"
        rm -rf /var/lib/apt/lists/*
    elif command -v apk >/dev/null 2>&1; then
        apk add --no-cache "$@"
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y "$@"
    elif command -v yum >/dev/null 2>&1; then
        yum install -y "$@"
    else
        echo "ERROR: Unsupported package manager. Missing packages: $*" >&2
        exit 1
    fi
}

ensure_dependencies() {
    if ! command -v jq >/dev/null 2>&1; then
        install_packages jq
    fi
}

echo "Activating feature '${FEATURE_ID}' (configureClaude=${CONFIGURECLAUDE}, configureAntigravity=${CONFIGUREANTIGRAVITY}, nodeCommand=${NODECOMMAND})"

ensure_dependencies

mkdir -p "$SHARE_DIR"
cat > "${SHARE_DIR}/config.env" <<EOF
CONFIGURE_CLAUDE=${CONFIGURECLAUDE}
CONFIGURE_ANTIGRAVITY=${CONFIGUREANTIGRAVITY}
NODE_COMMAND='${NODECOMMAND}'
EOF
install -m 0755 "${SCRIPT_DIR}/post-create.sh" "${SHARE_DIR}/post-create.sh"

echo "Configured ${FEATURE_ID} post-create setup script at ${SHARE_DIR}/post-create.sh"
