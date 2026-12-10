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
