
# Claude Code CLI (claude-code-cli)

Installs Claude Code CLI (claude), the Anthropic VS Code extension, and optionally persists login and configuration across devcontainers.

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
| persist | Persist Claude Code authentication, settings, and history across devcontainers via a shared Docker named volume. | boolean | true |

## Customizations

### VS Code Extensions

- `anthropic.claude-code`

## What this feature installs

- **CLI**: Native `claude` binary at `/usr/local/bin/claude` via `https://claude.ai/install.sh` (no Node.js dependency required).
- **VS Code Extension**: `anthropic.claude-code`
- **Persistence (`persist`, default `true`)**:
  - Mounts the shared Docker named volume `claude-code-cli-config` at `/dc/claude`.
  - Sets `CLAUDE_CONFIG_DIR=/dc/claude` in shell profiles and symlinks `~/.claude` and `~/.claude.json` into `/dc/claude` during container creation so your login, settings, and history persist across new devcontainers and rebuilds.
  - Set `"persist": false` to keep `~/.claude` and `~/.claude.json` ephemeral inside the container.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/claude-code-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
