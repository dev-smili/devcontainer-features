
# Claude Code with Persistence (claude-code-cli)

Installs Claude Code CLI (claude), the Anthropic VS Code extension, and optionally persists login and configuration across rebuilds of the same devcontainer.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/claude-code-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Claude Code release channel ('stable' or 'latest') or a specific version (e.g., '2.1.58'). | string | stable |
| persist | Persist Claude Code authentication, settings, and history across rebuilds of the same devcontainer via the shared config-${devcontainerId} Docker named volume. | boolean | true |
| bypassShortcut | Optional shortcut command name to install in /usr/local/bin that runs claude with --dangerously-skip-permissions (e.g., 'cc'). Leave empty to disable. | string | - |

## Customizations

### VS Code Extensions

- `anthropic.claude-code`

## What this feature installs

- **CLI**: Native `claude` binary at `/usr/local/bin/claude` via `https://claude.ai/install.sh` (no Node.js dependency required).
- **Bypass Shortcut (`bypassShortcut`, default `""`)**: Optional wrapper script in `/usr/local/bin/<bypassShortcut>` (e.g., `cc`) that runs `claude --dangerously-skip-permissions`. Disabled by default.
- **VS Code Extension**: `anthropic.claude-code` (to opt out in a project's `devcontainer.json`, add `"-anthropic.claude-code"` to `customizations.vscode.extensions`)
- **Persistence (`persist`, default `true`)**:
  - Mounts the unified per-devcontainer Docker named volume `config-${devcontainerId}` at `/dc` and stores Claude Code data in `/dc/claude`.
  - Sets `CLAUDE_CONFIG_DIR=/dc/claude` in shell profiles and symlinks `~/.claude` and `~/.claude.json` into `/dc/claude` during container creation so your login, settings, and history persist across rebuilds of the same devcontainer while keeping distinct projects isolated.
  - Set `"persist": false` to keep `~/.claude` and `~/.claude.json` ephemeral inside the container.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/claude-code-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
