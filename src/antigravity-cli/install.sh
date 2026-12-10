#!/bin/sh
set -eu

FEATURE_ID="antigravity-cli"
SHARE_DIR="/usr/local/share/${FEATURE_ID}"
PERSIST_ROOT="/dc"
PERSIST_DIR="${PERSIST_ROOT}/gemini"
INSTALL_DIR="/usr/local/bin"
INSTALL_BIN="${INSTALL_DIR}/agy"
AGY_INSTALLER_URL="https://antigravity.google/cli/install.sh"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

PERSIST="${PERSIST:-true}"
BYPASSSHORTCUT="${BYPASSSHORTCUT:-}"
PERMISSIONPRESET="${PERMISSIONPRESET:-}"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: ${FEATURE_ID} install.sh must run as root." >&2
    exit 1
fi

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
    pkgs=""
    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
        pkgs="$pkgs curl"
    fi
    if ! command -v bash >/dev/null 2>&1; then
        pkgs="$pkgs bash"
    fi
    if ! command -v tar >/dev/null 2>&1; then
        pkgs="$pkgs tar"
    fi
    if ! command -v sha512sum >/dev/null 2>&1; then
        pkgs="$pkgs coreutils"
    fi
    if [ ! -d /etc/ssl/certs ] && [ ! -f /etc/ssl/cert.pem ]; then
        pkgs="$pkgs ca-certificates"
    fi
    if [ -n "$pkgs" ]; then
        # shellcheck disable=SC2086
        install_packages $pkgs
    fi
}

download_file() {
    url="$1"
    dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$dest"
    else
        wget -q -O "$dest" "$url"
    fi
}

echo "Activating feature '${FEATURE_ID}' (persist=${PERSIST}, bypassShortcut=${BYPASSSHORTCUT}, permissionPreset=${PERMISSIONPRESET})"

if [ -n "$BYPASSSHORTCUT" ]; then
    case "$BYPASSSHORTCUT" in
        *[!A-Za-z0-9._-]*|agy)
            echo "ERROR: Invalid bypassShortcut '${BYPASSSHORTCUT}'. Must be a simple command name (letters, digits, '.', '_', '-') and not 'agy'." >&2
            exit 1
            ;;
    esac
fi

case "$PERMISSIONPRESET" in
    ""|request-review|auto|turbo)
        ;;
    *)
        echo "ERROR: Invalid permissionPreset '${PERMISSIONPRESET}'. Must be one of: '', 'request-review', 'auto', 'turbo'." >&2
        exit 1
        ;;
esac

ensure_dependencies

TMP_DIR="$(mktemp -d)"
TMP_HOME="${TMP_DIR}/home"
INSTALLER="${TMP_DIR}/install.sh"
mkdir -p "$TMP_HOME"
trap 'rm -rf "$TMP_DIR"' EXIT

download_file "$AGY_INSTALLER_URL" "$INSTALLER"
chmod 0755 "$INSTALLER"

install -d -m 0755 "$INSTALL_DIR"
HOME="$TMP_HOME" bash "$INSTALLER" --dir "$INSTALL_DIR"

if [ ! -x "$INSTALL_BIN" ]; then
    echo "ERROR: Antigravity CLI installer did not produce ${INSTALL_BIN}." >&2
    exit 1
fi

if [ -n "$BYPASSSHORTCUT" ]; then
    SHORTCUT_BIN="${INSTALL_DIR}/${BYPASSSHORTCUT}"
    cat > "$SHORTCUT_BIN" <<EOF
#!/bin/sh
exec "${INSTALL_BIN}" --dangerously-skip-permissions "\$@"
EOF
    chmod 0755 "$SHORTCUT_BIN"
fi

mkdir -p "$SHARE_DIR"
cat > "${SHARE_DIR}/config.env" <<EOF
PERSIST=${PERSIST}
PERMISSION_PRESET=${PERMISSIONPRESET}
EOF
install -m 0755 "${SCRIPT_DIR}/on-create.sh" "${SHARE_DIR}/on-create.sh"

if [ "$PERSIST" = "true" ]; then
    OWNER="${_REMOTE_USER:-root}"
    if ! id "$OWNER" >/dev/null 2>&1; then
        OWNER="root"
    fi
    GROUP="$(id -gn "$OWNER" 2>/dev/null || echo "$OWNER")"

    # Pre-creating the mount root and subdirectory with the remote user's ownership
    # lets Docker initialize a fresh named volume with matching permissions on first mount.
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$PERSIST_ROOT"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$PERSIST_DIR"
fi

echo "Installed Antigravity CLI: $("$INSTALL_BIN" --version 2>/dev/null || echo "$INSTALL_BIN")"
