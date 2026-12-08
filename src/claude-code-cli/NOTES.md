## What this feature installs

- **CLI**: Native `claude` binary at `/usr/local/bin/claude` via `https://claude.ai/install.sh` (no Node.js dependency required).
- **Bypass Shortcut (`bypassShortcut`, default `""`)**: Optional wrapper script in `/usr/local/bin/<bypassShortcut>` (e.g., `cc`) that runs `claude --dangerously-skip-permissions`. Disabled by default.
- **VS Code Extension**: `anthropic.claude-code` (to opt out in a project's `devcontainer.json`, add `"-anthropic.claude-code"` to `customizations.vscode.extensions`)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `smili-config-${devcontainerId}` at `/dc` and stores Claude Code data in `/dc/claude`.
  - Sets `CLAUDE_CONFIG_DIR=/dc/claude` in shell profiles and symlinks `~/.claude` and `~/.claude.json` into `/dc/claude` during container creation so your login, settings, and history persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.claude` and `~/.claude.json` ephemeral inside the container.
