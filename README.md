# Dev Container Features

A collection of [Dev Container Features](https://containers.dev/implementors/features/) published to GitHub Container Registry (`ghcr.io/dev-smili/devcontainer-features`), designed to preload AI coding, GitHub, Smili, and runtime manager (`mise`) CLIs, their VS Code extensions, and optional per-devcontainer config/auth persistence across rebuilds.

## Features

| Feature | ID | CLI Installed | VS Code Extension | Persistence Path (in `config-${devcontainerId}` → `/dc`) |
| --- | --- | --- | --- | --- |
| [Claude Code CLI](./src/claude-code-cli) | `claude-code-cli` | `claude` (`/usr/local/bin/claude`) | `anthropic.claude-code` | `/dc/claude` |
| [Antigravity CLI](./src/antigravity-cli) | `antigravity-cli` | `agy` (`/usr/local/bin/agy`) | `Google.google-antigravity` | `/dc/gemini` |
| [Codex CLI](./src/codex-cli) | `codex-cli` | `codex` (`/usr/local/bin/codex`) | `openai.chatgpt` | `/dc/codex` |
| [GitHub CLI](./src/github-cli) | `github-cli` | `gh` (`/usr/local/bin/gh`) | — | `/dc/gh`, `/dc/git/gitconfig` |
| [Smili CLI](./src/smili-cli) | `smili-cli` | `smili` (`/usr/local/bin/smili`) | — | — |
| [mise](./src/mise) | `mise` | `mise` (`/usr/local/bin/mise`) | — | `/dc/mise` (opt-in) |
| [Integrated Browser MCP](./src/integrated-browser-mcp) | `integrated-browser-mcp` | — | `thimo.integrated-browser-mcp` | Uses `/dc/claude` & `/dc/gemini` when persisted |

## Usage

### In a project's `devcontainer.json`

```jsonc
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/dev-smili/devcontainer-features/claude-code-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/antigravity-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/codex-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/github-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/smili-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/mise:1": {},
    "ghcr.io/dev-smili/devcontainer-features/integrated-browser-mcp:1": {}
  }
}
```

### Preload in every new Dev Container (VS Code User Settings)

To automatically include these features in every devcontainer you create or open in VS Code, add them to your VS Code User `settings.json` under `dev.containers.defaultFeatures`:

```jsonc
{
  "dev.containers.defaultFeatures": {
    "ghcr.io/dev-smili/devcontainer-features/claude-code-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/antigravity-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/codex-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/github-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/smili-cli:1": {},
    "ghcr.io/dev-smili/devcontainer-features/mise:1": {},
    "ghcr.io/dev-smili/devcontainer-features/integrated-browser-mcp:1": {}
  }
}
```

Each feature shares a single unified volume per devcontainer (`config-${devcontainerId}` mounted at `/dc`), so all CLI auth survives rebuilds of the same devcontainer while keeping different projects isolated (allowing separate accounts per project).

### Options

#### `claude-code-cli`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `string` | `"stable"` | Release channel (`"stable"`, `"latest"`) or a specific version (e.g., `"2.1.58"`). |
| `persist` | `boolean` | `true` | Persist `~/.claude` and `~/.claude.json` across rebuilds via `/dc/claude` in the unified `config-${devcontainerId}` Docker named volume. |
| `bypassShortcut` | `string` | `""` | Optional shortcut command name in `/usr/local/bin` running `claude --dangerously-skip-permissions` (e.g., `"cc"`). |

#### `antigravity-cli`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `persist` | `boolean` | `true` | Persist `~/.gemini` across rebuilds via `/dc/gemini` in the unified `config-${devcontainerId}` Docker named volume. |
| `bypassShortcut` | `string` | `""` | Optional shortcut command name in `/usr/local/bin` running `agy --dangerously-skip-permissions` (e.g., `"gem"`). |
| `permissionPreset` | `string` | `""` | Optional initial permission preset (`"request-review"`, `"auto"`, or `"turbo"`) seeded into `~/.gemini/config/config.json` and `~/.gemini/antigravity-cli/settings.json` only when those files do not already exist. |

#### `codex-cli`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `string` | `"latest"` | Codex CLI version (`"latest"`) or a specific version (e.g., `"0.175.0"`). |
| `persist` | `boolean` | `true` | Persist `~/.codex` across rebuilds via `/dc/codex` in the unified `config-${devcontainerId}` Docker named volume. |
| `bypassShortcut` | `string` | `""` | Optional shortcut command name in `/usr/local/bin` running `codex --yolo` (e.g., `"cx"`). |

#### `github-cli`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `string` | `"latest"` | GitHub CLI version (`"latest"`) or a specific version (e.g., `"2.106.1"`). |
| `persist` | `boolean` | `true` | Persist `~/.config/gh` and `~/.gitconfig` across rebuilds via `/dc/gh` and `/dc/git/gitconfig` in the unified `config-${devcontainerId}` Docker named volume. |

#### `smili-cli`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `string` | `"latest"` | Smili CLI version (`"latest"`) or a specific version (e.g., `"3.0.1"`). |

#### `mise`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `string` | `"latest"` | mise version (`"latest"`) or a specific version (e.g., `"2026.12.6"`). |
| `persist` | `boolean` | `false` | Opt-in persistence for `~/.local/share/mise`, `~/.config/mise`, `~/.cache/mise`, and `~/.local/state/mise` across rebuilds via `/dc/mise` in the unified `config-${devcontainerId}` Docker named volume. |

#### `integrated-browser-mcp`

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `configureClaude` | `boolean` | `true` | Pre-configure `integrated-browser-mcp` in Claude Code's config (`~/.claude.json` or `$CLAUDE_CONFIG_DIR/.claude.json`) without breaking symlinks or overwriting an existing entry. |
| `configureAntigravity` | `boolean` | `true` | Pre-configure `integrated-browser-mcp` in Antigravity's global MCP config (`~/.gemini/config/mcp_config.json`) without overwriting an existing entry. |
| `nodeCommand` | `string` | `"node"` | Node.js executable command or absolute path used to run `~/.integrated-browser-mcp/mcp-server.mjs`. |

To disable persistence for a specific project while still installing the CLI and VS Code extension:

```jsonc
"features": {
  "ghcr.io/dev-smili/devcontainer-features/claude-code-cli:1": {
    "persist": false
  },
  "ghcr.io/dev-smili/devcontainer-features/antigravity-cli:1": {
    "persist": false
  },
  "ghcr.io/dev-smili/devcontainer-features/codex-cli:1": {
    "persist": false
  },
  "ghcr.io/dev-smili/devcontainer-features/github-cli:1": {
    "persist": false
  }
}
```

To opt out of the contributed VS Code extension(s) in a project's `devcontainer.json`, prefix the extension ID with `-`:

```jsonc
"customizations": {
  "vscode": {
    "extensions": [
      "-anthropic.claude-code",
      "-Google.google-antigravity",
      "-openai.chatgpt",
      "-thimo.integrated-browser-mcp"
    ]
  }
}
```

## Testing

Open the repo in its devcontainer (which preinstalls `@devcontainers/cli` and `docker-in-docker`), or install `@devcontainers/cli` locally (`npm install -g @devcontainers/cli`) alongside Docker, then run:

```bash
# Run all autogenerated, scenario, and global tests
devcontainer features test .

# Test a single feature (autogenerated + scenarios)
devcontainer features test -p . -f claude-code-cli
devcontainer features test -p . -f antigravity-cli
devcontainer features test -p . -f codex-cli
devcontainer features test -p . -f github-cli
devcontainer features test -p . -f smili-cli
devcontainer features test -p . -f mise
devcontainer features test -p . -f integrated-browser-mcp

# Run only custom scenarios from test/<feature>/scenarios.json
devcontainer features test -p . -f claude-code-cli --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f antigravity-cli --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f codex-cli --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f github-cli --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f smili-cli --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f mise --skip-autogenerated --skip-duplicated
devcontainer features test -p . -f integrated-browser-mcp --skip-autogenerated --skip-duplicated

# Run only the combined global scenario from test/_global/scenarios.json
devcontainer features test -p . --global-scenarios-only

# Test autogenerated defaults against a specific base image
devcontainer features test --skip-scenarios -f claude-code-cli -i mcr.microsoft.com/devcontainers/base:ubuntu .
```

GitHub Actions runs this test matrix automatically on pushes to `main` and pull requests via [.github/workflows/ci.yaml](./.github/workflows/ci.yaml).

## Publishing

Changes merged to `main` that modify `src/**` (or manual runs of the **Release Dev Container Features & Generate Docs** workflow via [.github/workflows/release.yaml](./.github/workflows/release.yaml)) automatically publish the features to `ghcr.io/dev-smili/devcontainer-features` and open a pull request for any updated feature READMEs.

## Contributing

Contributions are welcome! Feel free to open an issue or submit a pull request for new features, improvements, or bug fixes. Please run `devcontainer features test` locally (matching [.github/workflows/ci.yaml](./.github/workflows/ci.yaml)) and include tests for any changes.
