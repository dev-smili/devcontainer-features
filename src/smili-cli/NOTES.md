## What this feature installs

- **CLI**: Standalone `smili` binary at `/usr/local/bin/smili` from [`github.com/dev-smili/cli/releases`](https://github.com/dev-smili/cli/releases) with SHA256 checksum verification (no Node.js dependency required).
- **Wrapped Utilities**: `smili` delegates to tools installed in the container when invoked (`git` for `smili git clean`, `gh` for `smili gh login`, and `lsof` for `smili port free`).
