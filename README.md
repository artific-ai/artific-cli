# artific

The `artific` command releases an Artific Core bundle kept as files: it checks the bundle against
Core, tries it in a test organisation, publishes a version and submits it for the marketplace.
This repository holds its releases and the GitHub Action that runs it in a pipeline. Its source
lives elsewhere, and this repository is written by its release workflow alone: never edit it by
hand.

Each release `v<version>` carries one archive per system and a `SHA256SUMS` file:

| System | Archive |
| --- | --- |
| Linux, x86-64 (static) | `artific-<version>-x86_64-unknown-linux-musl.tar.gz` |
| Linux, ARM64 (static) | `artific-<version>-aarch64-unknown-linux-musl.tar.gz` |
| macOS, Apple silicon | `artific-<version>-aarch64-apple-darwin.tar.gz` |
| macOS, Intel | `artific-<version>-x86_64-apple-darwin.tar.gz` |

In a workflow, name the same version twice, once for the action and once for the binary:

```yaml
- uses: artific-ai/artific-cli@v0.1.0
  with:
    version: 0.1.0
    command: check
    args: --project bundles/support-desk
    endpoint: ${{ vars.ARTIFIC_ENDPOINT }}
    api-key: ${{ secrets.ARTIFIC_API_KEY }}
```

The action downloads the archive for the runner, refuses it unless its sha256 is the one
`SHA256SUMS` names, and runs one step: `build`, `check`, `try`, `publish`, `submit` or `pull`.
How to lay out a bundle, every step and a complete workflow are in the Artific Core guide,
*Release a bundle with the artific command*.
