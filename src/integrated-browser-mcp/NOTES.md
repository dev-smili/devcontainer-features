## What this feature installs

- **VS Code Extension**: `thimo.integrated-browser-mcp` (to opt out in a project's `devcontainer.json`, add `"-thimo.integrated-browser-mcp"` to `customizations.vscode.extensions`)
- **Claude Code MCP pre-configuration (`configureClaude`, default `true`)**:
  - Runs in `postCreateCommand` (after `claude-code-cli`'s `onCreateCommand` sets up `/dc/claude` and `~/.claude.json` symlinks, and before VS Code activates the extension).
  - Resolves `$CLAUDE_CONFIG_DIR/.claude.json` (or follows the `~/.claude.json` symlink) and merges `mcpServers["integrated-browser-mcp"]` pointing to `~/.integrated-browser-mcp/mcp-server.mjs` without breaking the symlink or overwriting an existing entry.
  - Because the entry is already present when `thimo.integrated-browser-mcp` activates, the extension skips its atomic rename of `~/.claude.json` and leaves the persisted `/dc/claude/.claude.json` symlink intact.
- **Antigravity MCP pre-configuration (`configureAntigravity`, default `true`)**:
  - Merges `mcpServers["integrated-browser-mcp"]` into `~/.gemini/config/mcp_config.json` (persisted via `~/.gemini -> /dc/gemini` when `antigravity-cli` has persistence enabled) without overwriting an existing entry.
- **Codex CLI**: Automatically configured by `thimo.integrated-browser-mcp` via `codex mcp add` (which respects `CODEX_HOME=/dc/codex` and `~/.codex -> /dc/codex` when `codex-cli` is installed).
- **Node.js executable (`nodeCommand`, default `"node"`)**: Set to an absolute Node.js path if `node` is not on your MCP client's `PATH`.
