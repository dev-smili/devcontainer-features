
# Antigravity with Persistence (antigravity-cli)

Installs Google Antigravity CLI (agy), the Google Antigravity VS Code extension, and optionally persists login and configuration across rebuilds of the same devcontainer.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/antigravity-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| persist | Persist Antigravity CLI authentication, settings, and history across rebuilds of the same devcontainer via the shared config-${devcontainerId} Docker named volume. | boolean | true |
| bypassShortcut | Optional shortcut command name to install in /usr/local/bin that runs agy with --dangerously-skip-permissions (e.g., 'gem'). Leave empty to disable. | string | - |
| permissionPreset | Optional initial Antigravity permission preset to seed on first container creation ('request-review', 'auto', or 'turbo'). Seeds ~/.gemini/config/config.json and ~/.gemini/antigravity-cli/settings.json only when those files do not already exist. Leave empty to use Antigravity's built-in defaults. | string | - |

## Customizations

### VS Code Extensions

- `Google.google-antigravity`

## What this feature installs

- **CLI**: Native `agy` (Google Antigravity CLI) binary at `/usr/local/bin/agy` via `https://antigravity.google/cli/install.sh`.
- **Bypass Shortcut (`bypassShortcut`, default `""`)**: Optional wrapper script in `/usr/local/bin/<bypassShortcut>` (e.g., `gem`) that runs `agy --dangerously-skip-permissions`. Disabled by default.
- **Permission Preset (`permissionPreset`, default `""`)**: Optional initial permission preset (`request-review`, `auto`, or `turbo`) seeded on first container creation into `~/.gemini/config/config.json` (for the VS Code extension) and `~/.gemini/antigravity-cli/settings.json` (for `agy`). Only writes each file when it does not already exist, so persisted changes survive rebuilds. Disabled by default.
- **VS Code Extension**: `Google.google-antigravity` (to opt out in a project's `devcontainer.json`, add `"-Google.google-antigravity"` to `customizations.vscode.extensions`)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `config-${devcontainerId}` at `/dc` and stores Antigravity CLI data in `/dc/gemini`.
  - Symlinks `~/.gemini` to `/dc/gemini` during container creation so Antigravity CLI settings, history, and file-based tokens persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.gemini` ephemeral inside the container.
  - **Note on headless Linux containers**: You can also authenticate headlessly via Application Default Credentials (`AGY_ADC_AUTH=true`) or `GEMINI_API_KEY` with `"modelProvider": "gemini"` in `~/.gemini/antigravity-cli/settings.json`.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/antigravity-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
