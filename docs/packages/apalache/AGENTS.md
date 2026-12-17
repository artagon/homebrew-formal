# `apalache` (`artagon/formal/apalache`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/apalache.rb`)
- **Upstream:** `https://apalache-mc.org/` (`https://github.com/apalache-mc/apalache`, `Apache-2.0`)
- **Binaries & Assets:** `apalache-mc`, `libexec/lib/apalache.jar`, `pkgshare/SOLVER_NOTICES.txt`

`apalache` is a symbolic SMT-backed model checker and Snowcat type checker for TLA+ bundling per-architecture Z3 and cvc5 native libraries.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Embedded TLA+ telemetry | Embedded `util.ExecutionStatisticsCollector` can trigger DNS/HTTPS statistics beacons | Recompiled with canonical 3-method `patches/tlaplus-disable-telemetry.patch` and injected into `apalache.jar`; JEP 418 DNS-spy verified (0 lookups, 0 `~/.tlaplus` writes); set `TLAPLUS_ENABLE_STATS=1` to opt in |
| gRPC server bind (`apalache-mc server`) | Binds `0.0.0.0:8822` (wildcard all interfaces) | Fails closed (`exit 2`) unless `APALACHE_ALLOW_WILDCARD_BIND=1` is explicitly exported on a trusted network |
| Bundled native solvers | Bundled inside `apalache.jar` without install-time audit | Install fails closed if host Z3 (`libz3`) or cvc5 (`libcvc5jni`) is missing and writes third-party notice inventory to `$(brew --prefix artagon/formal/apalache)/share/apalache/SOLVER_NOTICES.txt` |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/apalache
apalache-mc check --length=10 --inv=TypeOK Spec.tla
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/apalache`.
