# Package Configuration & `AGENTS.md` Guides

Each guide below documents the exact configuration paths, environment variables, upstream defaults vs. `artagon/formal` tap-hardened defaults, telemetry/network posture, solver pins, and caveats for each packaged formal-verification tool.

Published bottles for `arm64_tahoe`, `arm64_linux`, and `x86_64_linux` carry
SLSA v1 and Sigstore provenance signed exclusively by
`artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`.
Verify bottles with `HOMEBREW_VERIFY_ATTESTATIONS=1` or
[`scripts/verify-provenance.sh`](../../scripts/verify-provenance.sh).

| Package | Kind | Domain | Guide |
| :--- | :--- | :--- | :--- |

*(Per-package guides are added alongside each published formula, starting with the `manyan` canary.)*

For tap-wide hardening, bottle provenance, and maintenance invariants, see [`docs/agent-context.md`](../agent-context.md).
