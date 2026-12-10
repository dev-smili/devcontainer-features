
# Codex with Persistence (codex-cli)

Installs OpenAI Codex CLI (codex), the OpenAI ChatGPT / Codex VS Code extension, and optionally persists login and configuration across rebuilds of the same devcontainer.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/codex-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Codex CLI version to install ('latest' or a specific version, e.g., '0.175.0'). | string | latest |
| persist | Persist Codex CLI authentication, settings, and history across rebuilds of the same devcontainer via the shared config-${devcontainerId} Docker named volume. | boolean | true |
| bypassShortcut | Optional shortcut command name to install in /usr/local/bin that runs codex with --yolo (e.g., 'cx'). Leave empty to disable. | string | - |

## Customizations

### VS Code Extensions

- `openai.chatgpt`

## What this feature installs

- **CLI**: Native `codex` binary at `/usr/local/bin/codex` (standalone package under `/usr/local/lib/codex-cli`) installed via `https://chatgpt.com/codex/install.sh` (no Node.js dependency required).
- **Bypass Shortcut (`bypassShortcut`, default `""`)**: Optional wrapper script in `/usr/local/bin/<bypassShortcut>` (e.g., `cx`) that runs `codex --yolo`. Disabled by default.
- **VS Code Extension**: `openai.chatgpt` (to opt out in a project's `devcontainer.json`, add `"-openai.chatgpt"` to `customizations.vscode.extensions`)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `config-${devcontainerId}` at `/dc` and stores Codex CLI data in `/dc/codex`.
  - Sets `CODEX_HOME=/dc/codex` in shell profiles and symlinks `~/.codex` to `/dc/codex` during container creation so your login, settings, and history persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.codex` ephemeral inside the container.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/codex-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
