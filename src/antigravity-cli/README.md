
# Antigravity CLI (antigravity-cli)

Installs Google Antigravity CLI (agy), the Google Antigravity VS Code extension, and optionally persists login and configuration across devcontainers.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/antigravity-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| persist | Persist Antigravity CLI authentication, settings, and history across devcontainers via a shared Docker named volume. | boolean | true |

## Customizations

### VS Code Extensions

- `Google.google-antigravity`

## What this feature installs

- **CLI**: Native `agy` (Google Antigravity CLI) binary at `/usr/local/bin/agy` via `https://antigravity.google/cli/install.sh`
- **VS Code Extension**: `Google.google-antigravity`
- **Persistence (`persist`, default `true`)**:
  - Mounts the shared Docker named volume `antigravity-cli-config` at `/dc/gemini`.
  - Symlinks `~/.gemini` to `/dc/gemini` during container creation so Antigravity CLI settings, history, and file-based tokens persist across new devcontainers and rebuilds.
  - Set `"persist": false` to keep `~/.gemini` ephemeral inside the container.
  - **Note on headless Linux containers**: You can also authenticate headlessly via Application Default Credentials (`AGY_ADC_AUTH=true`) or `GEMINI_API_KEY` with `"modelProvider": "gemini"` in `~/.gemini/antigravity-cli/settings.json`.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/antigravity-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
