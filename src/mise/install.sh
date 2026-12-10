#!/bin/sh
set -eu

FEATURE_ID="mise"
SHARE_DIR="/usr/local/share/${FEATURE_ID}"
PERSIST_ROOT="/dc"
PERSIST_DIR="${PERSIST_ROOT}/mise"
INSTALL_DIR="/usr/local/bin"
INSTALL_BIN="${INSTALL_DIR}/mise"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

VERSION="${VERSION:-latest}"
PERSIST="${PERSIST:-false}"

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
    if ! command -v tar >/dev/null 2>&1; then
        pkgs="$pkgs tar"
    fi
    if ! command -v gzip >/dev/null 2>&1; then
        pkgs="$pkgs gzip"
    fi
    if ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then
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

resolve_latest_version() {
    tag=""
    if command -v curl >/dev/null 2>&1; then
        effective_url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jdx/mise/releases/latest 2>/dev/null || true)"
        case "$effective_url" in
            */releases/tag/*)
                tag="${effective_url##*/}"
                ;;
        esac
    fi
    if [ -z "$tag" ]; then
        api_json=""
        if command -v curl >/dev/null 2>&1; then
            api_json="$(curl -fsSL https://api.github.com/repos/jdx/mise/releases/latest)"
        else
            api_json="$(wget -q -O - https://api.github.com/repos/jdx/mise/releases/latest)"
        fi
        tag="$(printf '%s' "$api_json" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
    fi
    tag="${tag#v}"
    if [ -z "$tag" ]; then
        echo "ERROR: Failed to resolve latest mise version." >&2
        exit 1
    fi
    printf '%s' "$tag"
}

is_musl() {
    if [ -f /etc/alpine-release ]; then
        return 0
    fi
    if command -v ldd >/dev/null 2>&1 && ldd --version 2>&1 | grep -qi musl; then
        return 0
    fi
    return 1
}

detect_arch() {
    case "$(uname -m)" in
        x86_64|amd64)
            arch="x64"
            ;;
        aarch64|arm64)
            arch="arm64"
            ;;
        armv7l)
            arch="armv7"
            ;;
        *)
            echo "ERROR: Unsupported architecture '$(uname -m)'." >&2
            exit 1
            ;;
    esac
    if is_musl; then
        arch="${arch}-musl"
    fi
    printf '%s' "$arch"
}

verify_sha256() {
    expected="$1"
    file="$2"
    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$file" | awk '{print $1}')"
    else
        actual="$(shasum -a 256 "$file" | awk '{print $1}')"
    fi
    if [ "$expected" != "$actual" ]; then
        echo "ERROR: SHA256 checksum mismatch for ${file} (expected ${expected}, got ${actual})." >&2
        exit 1
    fi
}

append_line_if_missing() {
    file="$1"
    line="$2"
    if [ -f "$file" ] && ! grep -Fq "$line" "$file"; then
        printf '\n%s\n' "$line" >> "$file"
    fi
}

echo "Activating feature '${FEATURE_ID}' (version=${VERSION}, persist=${PERSIST})"

ensure_dependencies

if [ "$VERSION" = "latest" ]; then
    VERSION="$(resolve_latest_version)"
else
    VERSION="${VERSION#v}"
fi

case "$VERSION" in
    ""|*[!A-Za-z0-9._-]*)
        echo "ERROR: Invalid mise version '${VERSION}'." >&2
        exit 1
        ;;
esac

ARCH="$(detect_arch)"
TARBALL="mise-v${VERSION}-linux-${ARCH}.tar.gz"
CHECKSUMS="SHASUMS256.txt"
BASE_URL="https://github.com/jdx/mise/releases/download/v${VERSION}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

download_file "${BASE_URL}/${TARBALL}" "${TMP_DIR}/${TARBALL}"
download_file "${BASE_URL}/${CHECKSUMS}" "${TMP_DIR}/${CHECKSUMS}"

EXPECTED_SHA="$(awk -v file="$TARBALL" '{ f=$2; sub(/^\*/, "", f); sub(/^\.\//, "", f); if (f == file) { print $1; exit } }' "${TMP_DIR}/${CHECKSUMS}")"
if [ -z "$EXPECTED_SHA" ]; then
    echo "ERROR: Could not find checksum for ${TARBALL} in ${CHECKSUMS}." >&2
    exit 1
fi
verify_sha256 "$EXPECTED_SHA" "${TMP_DIR}/${TARBALL}"

tar -xzf "${TMP_DIR}/${TARBALL}" -C "${TMP_DIR}"
SOURCE_BIN=""
for candidate in "${TMP_DIR}/mise/bin/mise" "${TMP_DIR}/bin/mise"; do
    if [ -e "$candidate" ]; then
        SOURCE_BIN="$candidate"
        break
    fi
done
if [ -z "$SOURCE_BIN" ]; then
    echo "ERROR: mise archive did not contain mise/bin/mise or bin/mise." >&2
    exit 1
fi

install -d -m 0755 "$INSTALL_DIR"
install -m 0755 "$SOURCE_BIN" "$INSTALL_BIN"

mkdir -p "$SHARE_DIR"
cat > "${SHARE_DIR}/config.env" <<EOF
PERSIST=${PERSIST}
EOF
install -m 0755 "${SCRIPT_DIR}/on-create.sh" "${SHARE_DIR}/on-create.sh"

DATA_DIR="${PERSIST_DIR}/data"
CONFIG_DIR="${PERSIST_DIR}/config"
CACHE_DIR="${PERSIST_DIR}/cache"
STATE_DIR="${PERSIST_DIR}/state"

if [ "$PERSIST" = "true" ]; then
    OWNER="${_REMOTE_USER:-root}"
    if ! id "$OWNER" >/dev/null 2>&1; then
        OWNER="root"
    fi
    GROUP="$(id -gn "$OWNER" 2>/dev/null || echo "$OWNER")"

    # Pre-creating the mount root and subdirectories with the remote user's ownership
    # lets Docker initialize a fresh named volume with matching permissions on first mount.
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$PERSIST_ROOT"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$PERSIST_DIR"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$DATA_DIR"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$CONFIG_DIR"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$CACHE_DIR"
    install -d -m 0700 -o "$OWNER" -g "$GROUP" "$STATE_DIR"
fi

SHIMS_PATH_LINE='case ":${PATH}:" in *":${MISE_DATA_DIR:-${HOME}/.local/share/mise}/shims:"*) ;; *) export PATH="${MISE_DATA_DIR:-${HOME}/.local/share/mise}/shims:${PATH}" ;; esac'
BASH_ACTIVATE_LINE='if [ -x /usr/local/bin/mise ]; then eval "$(/usr/local/bin/mise activate bash)"; fi'
ZSH_ACTIVATE_LINE='if [ -x /usr/local/bin/mise ]; then eval "$(/usr/local/bin/mise activate zsh)"; fi'

mkdir -p /etc/profile.d
{
    if [ "$PERSIST" = "true" ]; then
        cat <<EOF
export MISE_DATA_DIR="${DATA_DIR}"
export MISE_CONFIG_DIR="${CONFIG_DIR}"
export MISE_CACHE_DIR="${CACHE_DIR}"
export MISE_STATE_DIR="${STATE_DIR}"
EOF
    fi
    printf '%s\n' "$SHIMS_PATH_LINE"
} > /etc/profile.d/00-mise.sh
chmod 0644 /etc/profile.d/00-mise.sh

if [ "$PERSIST" = "true" ]; then
    for rc_file in /etc/bash.bashrc /etc/zsh/zshenv /etc/zshenv; do
        append_line_if_missing "$rc_file" "export MISE_DATA_DIR=\"${DATA_DIR}\""
        append_line_if_missing "$rc_file" "export MISE_CONFIG_DIR=\"${CONFIG_DIR}\""
        append_line_if_missing "$rc_file" "export MISE_CACHE_DIR=\"${CACHE_DIR}\""
        append_line_if_missing "$rc_file" "export MISE_STATE_DIR=\"${STATE_DIR}\""
    done
fi

append_line_if_missing /etc/bash.bashrc "$SHIMS_PATH_LINE"
append_line_if_missing /etc/bash.bashrc "$BASH_ACTIVATE_LINE"

for zsh_env in /etc/zsh/zshenv /etc/zshenv; do
    append_line_if_missing "$zsh_env" "$SHIMS_PATH_LINE"
done

for zsh_rc in /etc/zsh/zshrc /etc/zshrc; do
    append_line_if_missing "$zsh_rc" "$ZSH_ACTIVATE_LINE"
done

echo "Installed mise: $("$INSTALL_BIN" --version)"
