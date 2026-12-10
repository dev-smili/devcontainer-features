## What this feature installs

- **CLI**: Native `codex` binary at `/usr/local/bin/codex` (standalone package under `/usr/local/lib/codex-cli`) installed via `https://chatgpt.com/codex/install.sh` (no Node.js dependency required).
- **Bypass Shortcut (`bypassShortcut`, default `""`)**: Optional wrapper script in `/usr/local/bin/<bypassShortcut>` (e.g., `cx`) that runs `codex --yolo`. Disabled by default.
- **VS Code Extension**: `openai.chatgpt` (to opt out in a project's `devcontainer.json`, add `"-openai.chatgpt"` to `customizations.vscode.extensions`)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `config-${devcontainerId}` at `/dc` and stores Codex CLI data in `/dc/codex`.
  - Sets `CODEX_HOME=/dc/codex` in shell profiles and symlinks `~/.codex` to `/dc/codex` during container creation so your login, settings, and history persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.codex` ephemeral inside the container.
