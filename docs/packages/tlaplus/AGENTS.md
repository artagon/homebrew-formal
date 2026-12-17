# `tlaplus` (`artagon/formal/tlaplus`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tlaplus.rb`)
- **Upstream:** `https://github.com/tlaplus/tlaplus` (`MIT`) + `tlaplus/CommunityModules` (`CommunityModules-deps.jar`)
- **Binaries & Assets:** `tlc`, `tlasany`, `pcal`, `tlatex`, `tlarepl`, `tlafmt-java`, `libexec/tla2tools.jar`, `libexec/CommunityModules-deps.jar`

`tlaplus` provides the full JVM TLA+ CLI suite (TLC model checker, SANY parser, PlusCal translator, TLATeX, REPL, and Java formatter) compiled from an immutable CalVer tag with `CommunityModules-deps.jar` wired into every wrapper.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Execution statistics telemetry | `ExecutionStatisticsCollector` writes `$HOME/.tlaplus/esc.txt` and sends DNS/HTTPS beacons when enabled | Patched at source (`patches/tlaplus-disable-telemetry.patch`) to disable telemetry and DNS beacons by default; verified with JEP 418 `InetAddressResolverProvider` DNS spy (0 lookups, 0 `~/.tlaplus` writes); set `TLAPLUS_ENABLE_STATS=1` to opt in |
| Release tag immutability | Upstream `v1.8.0` pre-release tag is rolling/mutable | Pinned to immutable CalVer tag (`YYYY.MM.DD.HHMMSS`) built offline via `ant` |
| Classpath & `TLA_LIBRARY` | Users must manually locate `tla2tools.jar` and `CommunityModules-deps.jar` | All 6 wrappers pre-configure `JAVA_HOME`, `tla2tools.jar`, and `CommunityModules-deps.jar` while honoring caller `TLA_LIBRARY` |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tlaplus
tlasany Spec.tla
tlc -workers auto -config Spec.cfg Spec.tla
tlarepl
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tlaplus`.
