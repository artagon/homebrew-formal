# Package Configuration & `AGENTS.md` Guides

Each guide below documents the exact configuration paths, environment variables, upstream defaults vs. `artagon/formal` tap-hardened defaults, telemetry/network posture, solver pins, and caveats for each packaged formal-verification tool.

Published bottles for `arm64_tahoe`, `arm64_linux`, and `x86_64_linux` carry
SLSA v1 and Sigstore provenance signed exclusively by
`artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`.
Verify bottles with `HOMEBREW_VERIFY_ATTESTATIONS=1` or
[`scripts/verify-provenance.sh`](../../scripts/verify-provenance.sh).

| Package | Kind | Domain | Guide |
| :--- | :--- | :--- | :--- |
| `manyan` | Formula | 1 (Native Non-JVM TLA+) | [`docs/packages/manyan/AGENTS.md`](manyan/AGENTS.md) |
| `tla-rs` | Formula | 1 (Native Non-JVM TLA+) | [`docs/packages/tla-rs/AGENTS.md`](tla-rs/AGENTS.md) |
| `tlaplus-tlx` | Formula | 1 (Native Non-JVM TLA+) | [`docs/packages/tlaplus-tlx/AGENTS.md`](tlaplus-tlx/AGENTS.md) |
| `tlauc` | Formula | 1 (Native Non-JVM TLA+) | [`docs/packages/tlauc/AGENTS.md`](tlauc/AGENTS.md) |
| `apalache` | Formula | 2 (JVM & Proof TLA+) | [`docs/packages/apalache/AGENTS.md`](apalache/AGENTS.md) |
| `tlaplus` | Formula | 2 (JVM & Proof TLA+) | [`docs/packages/tlaplus/AGENTS.md`](tlaplus/AGENTS.md) |
| `tlapm-mcp` | Formula | 2 (JVM & Proof TLA+) | [`docs/packages/tlapm-mcp/AGENTS.md`](tlapm-mcp/AGENTS.md) |
| `tlaps` | Formula | 2 (JVM & Proof TLA+) | [`docs/packages/tlaps/AGENTS.md`](tlaps/AGENTS.md) |
| `dafny` | Formula | 3 (Dafny & Pinned SMT Solvers) | [`docs/packages/dafny/AGENTS.md`](dafny/AGENTS.md) |
| `z3@4.16` | Formula | 3 (Dafny & Pinned SMT Solvers) | [`docs/packages/z3@4.16/AGENTS.md`](z3@4.16/AGENTS.md) |
| `tree-sitter-dafny` | Formula | 4 (Tree-sitter Grammars) | [`docs/packages/tree-sitter-dafny/AGENTS.md`](tree-sitter-dafny/AGENTS.md) |
| `tree-sitter-lean` | Formula | 4 (Tree-sitter Grammars) | [`docs/packages/tree-sitter-lean/AGENTS.md`](tree-sitter-lean/AGENTS.md) |
| `tree-sitter-quint` | Formula | 4 (Tree-sitter Grammars) | [`docs/packages/tree-sitter-quint/AGENTS.md`](tree-sitter-quint/AGENTS.md) |
| `tree-sitter-tlaplus` | Formula | 4 (Tree-sitter Grammars) | [`docs/packages/tree-sitter-tlaplus/AGENTS.md`](tree-sitter-tlaplus/AGENTS.md) |
| `tree-sitter-tlaplus-cfg` | Formula | 4 (Tree-sitter Grammars) | [`docs/packages/tree-sitter-tlaplus-cfg/AGENTS.md`](tree-sitter-tlaplus-cfg/AGENTS.md) |

For tap-wide hardening, bottle provenance, and maintenance invariants, see [`docs/agent-context.md`](../agent-context.md).
