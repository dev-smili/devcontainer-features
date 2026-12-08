
# GitHub CLI (github-cli)

Installs GitHub CLI (gh) and optionally persists login and configuration across rebuilds of the same devcontainer.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/github-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | GitHub CLI version to install ('latest' or a specific version, e.g., '2.106.1'). | string | latest |
| persist | Persist GitHub CLI authentication and configuration across rebuilds of the same devcontainer via the shared smili-config-${devcontainerId} Docker named volume. | boolean | true |

## What this feature installs

- **CLI**: Official `gh` binary at `/usr/local/bin/gh` from `github.com/cli/cli/releases` with SHA256 checksum verification.
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `smili-config-${devcontainerId}` at `/dc` and stores GitHub CLI data in `/dc/gh`.
  - Sets `GH_CONFIG_DIR=/dc/gh` in shell profiles and symlinks `~/.config/gh` to `/dc/gh` during container creation so your GitHub CLI login (`hosts.yml`) and configuration (`config.yml`) persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.config/gh` ephemeral inside the container.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/github-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
