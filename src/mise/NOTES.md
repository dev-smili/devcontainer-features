## What this feature installs

- **CLI**: Official `mise` binary at `/usr/local/bin/mise` from `github.com/jdx/mise/releases` with `SHASUMS256.txt` SHA256 checksum verification (supporting glibc and musl Linux targets).
- **Shell Integration**:
  - Prepends mise's `shims` directory to `PATH` in `/etc/profile.d/00-mise.sh`, `/etc/bash.bashrc`, `/etc/zsh/zshenv`, and `/etc/zshenv` so mise-managed tools work in login, interactive, and non-interactive shells.
  - Enables `mise activate bash` in `/etc/bash.bashrc` and `mise activate zsh` in `/etc/zsh/zshrc` and `/etc/zshrc`.
- **Persistence (`persist`, default `false`)**:
  - By default (`"persist": false`), mise keeps its data, configuration, cache, and state container-local/ephemeral so rebuilds start with clean toolchains.
  - Set `"persist": true` to store mise data under `/dc/mise` (`data`, `config`, `cache`, and `state`) in the unified per-devcontainer Docker named volume `config-${devcontainerId}` (mounted at `/dc`), export `MISE_DATA_DIR`, `MISE_CONFIG_DIR`, `MISE_CACHE_DIR`, and `MISE_STATE_DIR` in shell profiles, and symlink `~/.local/share/mise`, `~/.config/mise`, `~/.cache/mise`, and `~/.local/state/mise` during container creation.
