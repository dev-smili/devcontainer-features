## What this feature installs

- **CLI**: Official `gh` binary at `/usr/local/bin/gh` from `github.com/cli/cli/releases` with SHA256 checksum verification. (Assumes `git` CLI is already present in the container if you use Git.)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `config-${devcontainerId}` at `/dc`.
  - Stores GitHub CLI data in `/dc/gh`, exports `GH_CONFIG_DIR=/dc/gh` in shell profiles, and symlinks `~/.config/gh` to `/dc/gh` during container creation so your GitHub CLI login (`hosts.yml`) and configuration (`config.yml`) persist across rebuilds of the same devcontainer.
  - Stores global Git configuration in `/dc/git/gitconfig`, exports `GIT_CONFIG_GLOBAL=/dc/git/gitconfig` in shell profiles, and symlinks `~/.gitconfig` to `/dc/git/gitconfig` during container creation so `git config --global` settings (such as `user.name` and `user.email`) persist across rebuilds while keeping distinct projects isolated.
  - Set `"persist": false` to keep both `~/.config/gh` and `~/.gitconfig` ephemeral inside the container.
