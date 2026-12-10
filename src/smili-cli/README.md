
# Smili CLI (smili-cli)

Installs Smili CLI (smili), a standalone CLI of everyday developer utilities, from GitHub Releases with SHA256 verification.

## Example Usage

```json
"features": {
    "ghcr.io/dev-smili/devcontainer-features/smili-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Smili CLI version to install ('latest' or a specific version, e.g., '3.0.1'). | string | latest |

## What this feature installs

- **CLI**: Standalone `smili` binary at `/usr/local/bin/smili` from [`github.com/dev-smili/cli/releases`](https://github.com/dev-smili/cli/releases) with SHA256 checksum verification (no Node.js dependency required).
- **Wrapped Utilities**: `smili` delegates to tools installed in the container when invoked (`git` for `smili git clean`, `gh` for `smili gh login`, and `lsof` for `smili port free`).


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/dev-smili/devcontainer-features/blob/main/src/smili-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
