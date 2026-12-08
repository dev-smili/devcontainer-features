## What this feature installs

- **CLI**: Official `gh` binary at `/usr/local/bin/gh` from `github.com/cli/cli/releases` with SHA256 checksum verification.
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `smili-config-${devcontainerId}` at `/dc` and stores GitHub CLI data in `/dc/gh`.
  - Sets `GH_CONFIG_DIR=/dc/gh` in shell profiles and symlinks `~/.config/gh` to `/dc/gh` during container creation so your GitHub CLI login (`hosts.yml`) and configuration (`config.yml`) persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.config/gh` ephemeral inside the container.
