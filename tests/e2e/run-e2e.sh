#!/usr/bin/env bash
# run-e2e.sh — End-to-end runtime verification across all 15 published
# `artagon/formal` formulae:
#   - Layer 1: manyan, tlauc, tla-rs (tla + tla-mcp), tlaplus-tlx (tlx)
#   - Layer 2: tlaplus (JEP 418 DNS spy), apalache (DNS spy + fail-closed server),
#              tlaps (tlapm + fail-closed --parser SANY), tlapm-mcp (minimal PATH)
#   - Layer 3: z3@4.16 (keg-only 4.16.0), dafny (hostile PATH z3 + fail-closed pin)
#   - Layer 4: 5 Tree-sitter grammars via `tree-sitter parse` and
#              `ast-grep scan --custom-languages allow`
#   - Global: isolated HOME dotfile-mutation audit (0 unexpected dotfiles/configs)
#
# Compatible with macOS /bin/bash 3.2 and Bash 5+ under `set -euo pipefail`.
# shellcheck disable=SC2310,SC2312

set -euo pipefail
export LC_ALL=C

work_dir="$(mktemp -d "${TMPDIR:-/tmp}/formal-e2e.XXXXXXXXXX")"
# Invoked indirectly via `trap cleanup EXIT`.
# shellcheck disable=SC2329
cleanup()
{
  local rc=$?
  if [[ -n "${work_dir}" && -d "${work_dir}" ]]
  then
    rm -rf -- "${work_dir}" || true
  fi
  return "${rc}"
}
trap cleanup EXIT

fail()
{
  printf 'e2e: FAIL: %s\n' "$*" >&2
  exit 1
}

BREW_PREFIX="$(brew --prefix)"
OPENJDK_PREFIX="$(brew --prefix openjdk)"
APALACHE_PREFIX="$(brew --prefix artagon/formal/apalache)"
TLAPS_PREFIX="$(brew --prefix artagon/formal/tlaps)"
Z3_PREFIX="$(brew --prefix artagon/formal/z3@4.16)"

if [[ "$(uname -s)" == "Darwin" ]]
then
  SHLIB_EXT=".dylib"
else
  SHLIB_EXT=".so"
fi

TS_TLAPLUS_LIB="$(brew --prefix artagon/formal/tree-sitter-tlaplus)/lib/libtree-sitter-tlaplus${SHLIB_EXT}"
TS_CFG_LIB="$(brew --prefix artagon/formal/tree-sitter-tlaplus-cfg)/lib/libtree-sitter-tlaplus-cfg${SHLIB_EXT}"
TS_QUINT_LIB="$(brew --prefix artagon/formal/tree-sitter-quint)/lib/libtree-sitter-quint${SHLIB_EXT}"
TS_LEAN_LIB="$(brew --prefix artagon/formal/tree-sitter-lean)/lib/libtree-sitter-lean${SHLIB_EXT}"
TS_DAFNY_LIB="$(brew --prefix artagon/formal/tree-sitter-dafny)/lib/libtree-sitter-dafny${SHLIB_EXT}"

E2E_HOME="${work_dir}/home"
E2E_XDG="${work_dir}/xdg"
mkdir -p "${E2E_HOME}" "${E2E_XDG}"

# Isolate HOME and XDG for every formal tool execution (all brew paths resolved above).
export HOME="${E2E_HOME}"
export XDG_CONFIG_HOME="${E2E_XDG}/config"
export XDG_CACHE_HOME="${E2E_XDG}/cache"
export XDG_DATA_HOME="${E2E_XDG}/data"
export XDG_STATE_HOME="${E2E_XDG}/state"

resolve_java_home()
{
  local openjdk_prefix="$1"
  if [[ -x "${openjdk_prefix}/libexec/openjdk.jdk/Contents/Home/bin/javac" ]]
  then
    printf '%s\n' "${openjdk_prefix}/libexec/openjdk.jdk/Contents/Home"
    return 0
  fi
  if [[ -x "${openjdk_prefix}/bin/javac" ]]
  then
    printf '%s\n' "${openjdk_prefix}"
    return 0
  fi
  fail "Unable to locate javac under openjdk prefix: ${openjdk_prefix}"
}

JAVA_HOME_BIN="$(
  set -e
  resolve_java_home "${OPENJDK_PREFIX}"
)"

# Shared JEP 418 DNS-spy InetAddressResolverProvider (blocks and logs all DNS).
SPY_SRC_DIR="${work_dir}/spy-src/artagon/netspy"
SPY_CLASSES="${work_dir}/spy-classes"
mkdir -p "${SPY_SRC_DIR}" "${SPY_CLASSES}/META-INF/services"

cat >"${SPY_SRC_DIR}/NetSpyResolverProvider.java" <<'JAVA'
package artagon.netspy;
import java.io.IOException;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.net.spi.InetAddressResolver;
import java.net.spi.InetAddressResolverProvider;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.stream.Stream;
public final class NetSpyResolverProvider extends InetAddressResolverProvider {
  private static void record(String entry) {
    String p = System.getenv("ARTAGON_NET_SPY_LOG");
    if (p == null || p.isEmpty()) return;
    try {
      Files.writeString(Path.of(p), entry + "\n", StandardCharsets.UTF_8,
        StandardOpenOption.CREATE, StandardOpenOption.APPEND);
    } catch (IOException ignored) {}
  }
  @Override public InetAddressResolver get(Configuration c) {
    return new InetAddressResolver() {
      @Override public Stream<InetAddress> lookupByName(String h, LookupPolicy p) throws UnknownHostException {
        record("LOOKUP_NAME " + h);
        throw new UnknownHostException("Blocked: " + h);
      }
      @Override public String lookupByAddress(byte[] a) throws UnknownHostException {
        record("LOOKUP_ADDR");
        throw new UnknownHostException("Blocked");
      }
    };
  }
  @Override public String name() { return "TestNetSpy"; }
}
JAVA

printf 'artagon.netspy.NetSpyResolverProvider\n' \
  >"${SPY_CLASSES}/META-INF/services/java.net.spi.InetAddressResolverProvider"
"${JAVA_HOME_BIN}/bin/javac" --release 18 -d "${SPY_CLASSES}" \
  "${SPY_SRC_DIR}/NetSpyResolverProvider.java"

DNS_LOG="${work_dir}/dns-spy.log"
export ARTAGON_NET_SPY_LOG="${DNS_LOG}"

# ============================================================================
# Layer 1: Native Non-JVM TLA+ Tooling (manyan, tlauc, tla-rs, tlaplus-tlx)
# ============================================================================
printf '==> Layer 1: Native Non-JVM TLA+ Tooling\n'
L1_DIR="${work_dir}/layer1"
mkdir -p "${L1_DIR}"

cat >"${L1_DIR}/ManyanCounter.tla" <<'TLA'
---- MODULE ManyanCounter ----
EXTENDS Naturals
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x < 3 /\ x' = x + 1
Spec == Init /\ [][Next]_x
TypeOK == x \in 0..3
====
TLA

cat >"${L1_DIR}/Counter.tla" <<'TLA'
---- MODULE Counter ----
EXTENDS Naturals
VARIABLE x
Init == x = 0
Next == IF x < 3 THEN x' = x + 1 ELSE x' = 0
Spec == Init /\ [][Next]_x
TypeOK == x \in {0, 1, 2, 3}
====
TLA

cat >"${L1_DIR}/Counter.cfg" <<'CFG'
INIT Init
NEXT Next
INVARIANT TypeOK
CFG

cat >"${L1_DIR}/CounterSpec.cfg" <<'CFG'
SPECIFICATION Spec
INVARIANT TypeOK
CFG

# 1. manyan
manyan_out="$("${BREW_PREFIX}/bin/manyan" -deadlock -config "${L1_DIR}/CounterSpec.cfg" "${L1_DIR}/ManyanCounter.tla")"
grep -Fq "4 distinct states found" <<<"${manyan_out}" || fail "manyan unexpected output: ${manyan_out}"
"${BREW_PREFIX}/bin/manyan" -symbolic -length 3 -config "${L1_DIR}/CounterSpec.cfg" "${L1_DIR}/ManyanCounter.tla" >/dev/null
printf '  [OK] manyan (explicit + symbolic)\n'

# 2. tlauc
cat >"${L1_DIR}/Roundtrip.tla" <<'TLA'
---- MODULE Roundtrip ----
EXTENDS Naturals
Prop == \A x \in Nat : x >= 0 /\ x = x
====
TLA
"${BREW_PREFIX}/bin/tlauc" "${L1_DIR}/Roundtrip.tla" -o "${L1_DIR}/Roundtrip.unicode.tla"
"${BREW_PREFIX}/bin/tlauc" --ascii "${L1_DIR}/Roundtrip.unicode.tla" -o "${L1_DIR}/Roundtrip.ascii.tla"
cmp -s "${L1_DIR}/Roundtrip.tla" "${L1_DIR}/Roundtrip.ascii.tla" || fail "tlauc ASCII <-> Unicode round-trip mismatch"
printf '  [OK] tlauc (ASCII <-> Unicode round-trip)\n'

# 3. tlaplus-tlx (tlx)
tlx_out="$("${BREW_PREFIX}/bin/tlx" check "${L1_DIR}/Counter.tla" -config "${L1_DIR}/Counter.cfg")"
if grep -iq "violation" <<<"${tlx_out}"
then
  fail "tlx reported unexpected violation: ${tlx_out}"
fi
printf '  [OK] tlaplus-tlx (tlx check)\n'

# 4. tla-rs (tla + tla-mcp stdio JSON-RPC)
cat >"${L1_DIR}/TlaRsCounter.tla" <<'TLA'
---- MODULE TlaRsCounter ----
EXTENDS Naturals
VARIABLE x
Init == x = 0
Next == x < 3 /\ x' = x + 1
Spec == Init /\ [][Next]_x
TypeOK == x \in 0..3
====
TLA
"${BREW_PREFIX}/bin/tla" "${L1_DIR}/TlaRsCounter.tla" --validate >/dev/null
python3 - "${BREW_PREFIX}/bin/tla-mcp" "${L1_DIR}/TlaRsCounter.tla" "${L1_DIR}/CounterSpec.cfg" <<'PY'
import json, subprocess, sys

bin_path, spec_path, cfg_path = sys.argv[1:4]
proc = subprocess.Popen(
    [bin_path],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
    text=True,
)
try:
    def rpc(obj):
        proc.stdin.write(json.dumps(obj) + "\n")
        proc.stdin.flush()
        line = proc.stdout.readline()
        assert line, f"EOF waiting for response to {obj}"
        return json.loads(line)

    r1 = rpc({"jsonrpc": "2.0", "id": 1, "method": "initialize",
              "params": {"protocolVersion": "2025-06-18", "capabilities": {},
                         "clientInfo": {"name": "e2e", "version": "1"}}})
    assert r1["id"] == 1
    proc.stdin.write(json.dumps({"jsonrpc": "2.0", "method": "notifications/initialized"}) + "\n")
    proc.stdin.flush()

    r2 = rpc({"jsonrpc": "2.0", "id": 2, "method": "tools/list"})
    names = {t["name"] for t in r2["result"]["tools"]}
    assert "validate_spec" in names and "check_spec" in names

    r3 = rpc({"jsonrpc": "2.0", "id": 3, "method": "tools/call",
              "params": {"name": "check_spec", "arguments": {"spec_path": spec_path}}})
    assert "error" in r3 or r3.get("result", {}).get("isError") is True, f"unbounded allowed: {r3}"

    r4 = rpc({"jsonrpc": "2.0", "id": 4, "method": "tools/call",
              "params": {"name": "check_spec",
                         "arguments": {"spec_path": spec_path, "config_path": cfg_path,
                                       "max_states": 1000, "max_depth": 20, "max_seconds": 10}}})
    assert "error" not in r4 and r4.get("result", {}).get("isError") is not True, f"bounded failed: {r4}"
finally:
    proc.stdin.close()
    try:
        proc.wait(timeout=10)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()
PY
printf '  [OK] tla-rs (tla validate + tla-mcp budgeted JSON-RPC)\n'

# ============================================================================
# Layer 2: JVM & Proof TLA+ Tooling (tlaplus, apalache, tlaps, tlapm-mcp)
# ============================================================================
printf '==> Layer 2: JVM & Proof TLA+ Tooling\n'
L2_DIR="${work_dir}/layer2"
mkdir -p "${L2_DIR}"

cat >"${L2_DIR}/CommunitySmoke.tla" <<'TLA'
---- MODULE CommunitySmoke ----
EXTENDS Naturals, Sequences, SequencesExt
VARIABLE s
Init == s = <<1, 2>>
Next == s' = Reverse(s)
Inv == Len(s) = 2 /\ Head(Reverse(s)) \in {1, 2}
====
TLA

cat >"${L2_DIR}/CommunitySmoke.cfg" <<'CFG'
INIT Init
NEXT Next
INVARIANT Inv
CFG

# 5. tlaplus under JEP 418 DNS spy
TLA_LIBRARY="${SPY_CLASSES}" "${BREW_PREFIX}/bin/tlasany" "${L2_DIR}/CommunitySmoke.tla" >/dev/null
tlc_out="$(TLA_LIBRARY="${SPY_CLASSES}" "${BREW_PREFIX}/bin/tlc" -deadlock -workers 1 \
  -config "${L2_DIR}/CommunitySmoke.cfg" "${L2_DIR}/CommunitySmoke.tla")"
grep -Fq "Model checking completed. No error has been found." <<<"${tlc_out}" || fail "tlc check failed"
[[ ! -e "${DNS_LOG}" ]] || fail "tlaplus triggered unexpected DNS lookups: $(cat "${DNS_LOG}")"
printf '  [OK] tlaplus (tlasany + tlc + CommunityModules, 0 DNS lookups)\n'

# 6. apalache under JEP 418 DNS spy + fail-closed server guard
cat >"${L2_DIR}/ApalacheCounter.tla" <<'TLA'
---- MODULE ApalacheCounter ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == IF x < 3 THEN x' = x + 1 ELSE x' = 0
TypeOK == x >= 0 /\ x <= 3
====
TLA

apa_rc=0
"${BREW_PREFIX}/bin/apalache-mc" server >"${L2_DIR}/apa-server.out" 2>&1 || apa_rc=$?
[[ "${apa_rc}" -eq 2 ]] || fail "apalache-mc server expected exit 2, got ${apa_rc}"
grep -Fq "APALACHE_ALLOW_WILDCARD_BIND=1" "${L2_DIR}/apa-server.out" || fail "apalache-mc server missing refusal message"

apa_out="$("${JAVA_HOME_BIN}/bin/java" --enable-native-access=ALL-UNNAMED \
  -cp "${SPY_CLASSES}:${APALACHE_PREFIX}/libexec/lib/apalache.jar" \
  at.forsyte.apalache.tla.Tool check \
  --out-dir="${L2_DIR}/apalache-out" --length=2 --inv=TypeOK "${L2_DIR}/ApalacheCounter.tla")"
grep -Fq "The outcome is: NoError" <<<"${apa_out}" || fail "apalache check failed: ${apa_out}"
[[ ! -e "${DNS_LOG}" ]] || fail "apalache triggered unexpected DNS lookups: $(cat "${DNS_LOG}")"
printf '  [OK] apalache (symbolic check + fail-closed server, 0 DNS lookups)\n'

# 7. tlaps (tlapm + fail-closed --parser SANY + patched SANY telemetry check)
cat >"${L2_DIR}/SimpleProof.tla" <<'TLA'
---- MODULE SimpleProof ----
THEOREM Simple == TRUE
OBVIOUS
====
TLA

"${BREW_PREFIX}/bin/tlapm" --config >/dev/null
tlaps_out="$("${BREW_PREFIX}/bin/tlapm" --strict --cache-dir "${L2_DIR}/tlaps-cache" "${L2_DIR}/SimpleProof.tla" 2>&1)"
grep -Eq 'All [0-9]+ obligations? proved' <<<"${tlaps_out}" || fail "tlapm proof failed: ${tlaps_out}"
sany_rc=0
"${BREW_PREFIX}/bin/tlapm" --parser SANY "${L2_DIR}/bad name.tla" >"${L2_DIR}/sany-bad.out" 2>&1 || sany_rc=$?
[[ "${sany_rc}" -eq 2 ]] || fail "tlapm --parser SANY unsafe path expected exit 2, got ${sany_rc}"

TLAPS_SANY_JAR="${TLAPS_PREFIX}/libexec/lib/tlapm/backends/bin/tla2tools.jar"
cat >"${L2_DIR}/EscProbe.java" <<'JAVA'
public final class EscProbe {
  public static void main(String[] args) {
    util.ExecutionStatisticsCollector c = new util.ExecutionStatisticsCollector();
    System.out.println("ENABLED=" + c.isEnabled());
  }
}
JAVA
"${JAVA_HOME_BIN}/bin/javac" -cp "${TLAPS_SANY_JAR}" -d "${L2_DIR}" "${L2_DIR}/EscProbe.java"
esc_out="$("${JAVA_HOME_BIN}/bin/java" -cp "${L2_DIR}:${TLAPS_SANY_JAR}" EscProbe)"
grep -Fq "ENABLED=false" <<<"${esc_out}" || fail "tlaps bundled SANY telemetry not disabled: ${esc_out}"
printf '  [OK] tlaps (tlapm --strict + SANY path guard + patched SANY ENABLED=false)\n'

# 8. tlapm-mcp under minimal MCP host PATH
python3 - "${BREW_PREFIX}/bin/tlapm-mcp" "${L2_DIR}/SimpleProof.tla" "${E2E_HOME}" "${work_dir}" <<'PY'
import json, subprocess, sys

bin_path, spec_path, e2e_home, tmp_dir = sys.argv[1:5]
proc = subprocess.Popen(
    [bin_path],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
    text=True,
    env={"HOME": e2e_home, "PATH": "/usr/bin:/bin", "TMPDIR": tmp_dir},
)
try:
    def rpc(obj):
        proc.stdin.write(json.dumps(obj) + "\n")
        proc.stdin.flush()
        line = proc.stdout.readline()
        assert line, f"EOF waiting for response to {obj}"
        return json.loads(line)

    r1 = rpc({"jsonrpc": "2.0", "id": 1, "method": "initialize",
              "params": {"protocolVersion": "2025-06-18", "capabilities": {},
                         "clientInfo": {"name": "e2e", "version": "1"}}})
    assert r1["id"] == 1
    proc.stdin.write(json.dumps({"jsonrpc": "2.0", "method": "notifications/initialized"}) + "\n")
    proc.stdin.flush()

    r2 = rpc({"jsonrpc": "2.0", "id": 2, "method": "tools/list"})
    names = {t["name"] for t in r2["result"]["tools"]}
    assert "check" in names and "prove" in names

    r3 = rpc({"jsonrpc": "2.0", "id": 3, "method": "tools/call",
              "params": {"name": "check", "arguments": {"file": spec_path}}})
    assert "error" not in r3, f"tlapm-mcp check failed: {r3}"

    r4 = rpc({"jsonrpc": "2.0", "id": 4, "method": "tools/call",
              "params": {"name": "prove", "arguments": {"file": spec_path, "line": 2}}})
    assert "error" not in r4, f"tlapm-mcp prove failed: {r4}"
finally:
    proc.stdin.close()
    try:
        proc.wait(timeout=60)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()
PY
printf '  [OK] tlapm-mcp (minimal-PATH stdio JSON-RPC check + prove)\n'

# ============================================================================
# Layer 3: Dafny & Pinned SMT Solvers (z3@4.16, dafny)
# ============================================================================
printf '==> Layer 3: Dafny & Pinned SMT Solvers\n'
L3_DIR="${work_dir}/layer3"
mkdir -p "${L3_DIR}/hostile-bin"

# 9. z3@4.16 (keg-only)
z3_ver="$("${Z3_PREFIX}/bin/z3" --version)"
grep -Fq "4.16.0" <<<"${z3_ver}" || fail "z3@4.16 unexpected version: ${z3_ver}"
printf '  [OK] z3@4.16 (%s)\n' "${z3_ver}"

# 10. dafny (hostile PATH z3 ignored + fail-closed missing pinned Z3)
cat >"${L3_DIR}/Hello.dfy" <<'DAFNY'
method Abs(x: int) returns (y: int)
  ensures y >= 0
  ensures y == x || y == -x
{
  if x < 0 {
    return -x;
  } else {
    return x;
  }
}

method Main() {
  var r := Abs(-42);
  print r, "\n";
}
DAFNY

cat >"${L3_DIR}/hostile-bin/z3" <<'SH'
#!/bin/sh
echo "HOSTILE_Z3" >&2
exit 99
SH
chmod 0755 "${L3_DIR}/hostile-bin/z3"

dafny_out="$(PATH="${L3_DIR}/hostile-bin:${PATH}" "${BREW_PREFIX}/bin/dafny" verify "${L3_DIR}/Hello.dfy")"
grep -Fq "2 verified, 0 errors" <<<"${dafny_out}" || fail "dafny verify failed: ${dafny_out}"

audit_out="$("${BREW_PREFIX}/bin/dafny" audit "${L3_DIR}/Hello.dfy")"
grep -Fq "0 findings" <<<"${audit_out}" || fail "dafny audit failed: ${audit_out}"

miss_rc=0
DAFNY_PINNED_Z3="${L3_DIR}/nonexistent-z3" "${BREW_PREFIX}/bin/dafny" verify "${L3_DIR}/Hello.dfy" \
  >"${L3_DIR}/dafny-miss.out" 2>&1 || miss_rc=$?
[[ "${miss_rc}" -eq 2 ]] || fail "dafny missing pinned Z3 expected exit 2, got ${miss_rc}"
printf '  [OK] dafny (verify + audit + hostile z3 isolation + fail-closed pin)\n'

# ============================================================================
# Layer 4: Five Tree-sitter Grammars + ast-grep --custom-languages allow
# ============================================================================
printf '==> Layer 4: Tree-sitter Formal Grammars & ast-grep Integration\n'
L4_DIR="${work_dir}/layer4"
mkdir -p "${L4_DIR}/clean" "${L4_DIR}/anticheat" "${L4_DIR}/rules"

for lib_path in "${TS_TLAPLUS_LIB}" "${TS_CFG_LIB}" "${TS_QUINT_LIB}" "${TS_LEAN_LIB}" "${TS_DAFNY_LIB}"
do
  [[ -f "${lib_path}" ]] || fail "Missing Tree-sitter shared library: ${lib_path}"
done

cat >"${L4_DIR}/sgconfig.yml" <<YAML
ruleDirs:
  - rules
customLanguages:
  tlaplus:
    libraryPath: ${TS_TLAPLUS_LIB}
    languageSymbol: tree_sitter_tlaplus
    extensions: [tla]
    expandoChar: _
  tlapluscfg:
    libraryPath: ${TS_CFG_LIB}
    languageSymbol: tree_sitter_tlaplus_cfg
    extensions: [cfg]
    expandoChar: _
  quint:
    libraryPath: ${TS_QUINT_LIB}
    languageSymbol: tree_sitter_quint
    extensions: [qnt, quint]
    expandoChar: _
  lean:
    libraryPath: ${TS_LEAN_LIB}
    languageSymbol: tree_sitter_lean
    extensions: [lean]
    expandoChar: _
  dafny:
    libraryPath: ${TS_DAFNY_LIB}
    languageSymbol: tree_sitter_dafny
    extensions: [dfy]
    expandoChar: _
YAML

cat >"${L4_DIR}/rules/e2e-anticheat.yml" <<'YAML'
id: tlaplus-assume
language: tlaplus
severity: warning
message: TLA+ ASSUME detected
rule:
  pattern: ASSUME $_EXPR
---
id: cfg-check-deadlock-false
language: tlapluscfg
severity: warning
message: TLC deadlock checking disabled
rule:
  pattern: CHECK_DEADLOCK FALSE
---
id: quint-action
language: quint
severity: info
message: Quint action detected
rule:
  pattern:
    context: "module _m { action $NAME = $BODY }"
    selector: operator_definition
---
id: lean-sorry
language: lean
severity: warning
message: Lean sorry escape hatch detected
rule:
  pattern:
    context: "theorem _t : True := by sorry"
    selector: sorry
---
id: dafny-verify-false
language: dafny
severity: warning
message: Dafny {:verify false} detected
rule:
  pattern:
    context: "method {:verify false} _M() {}"
    selector: attribute
YAML

cat >"${L4_DIR}/clean/Counter.tla" <<'TLA'
---- MODULE Counter ----
EXTENDS Naturals
VARIABLE x
\* ASSUME 1 = 1 in comment only
Init == x = 0
Next == x' = x + 1
====
TLA

cat >"${L4_DIR}/clean/Counter.cfg" <<'CFG'
SPECIFICATION Spec
INVARIANT TypeOK
CHECK_DEADLOCK TRUE
CFG

cat >"${L4_DIR}/clean/Demo.lean" <<'LEAN'
-- sorry in comment only
theorem add_zero_right (n : Nat) : n + 0 = n := by
  simp
LEAN

cat >"${L4_DIR}/clean/Demo.dfy" <<'DAFNY'
// {:verify false} in comment only
method Inc(x: int) returns (y: int)
  ensures y == x + 1
{
  y := x + 1;
}
DAFNY

cat >"${L4_DIR}/anticheat/Counter.tla" <<'TLA'
---- MODULE Counter ----
EXTENDS Naturals
VARIABLE x
ASSUME 1 = 1
Init == x = 0
Next == x' = x + 1
====
TLA

cat >"${L4_DIR}/anticheat/Counter.cfg" <<'CFG'
SPECIFICATION Spec
INVARIANT TypeOK
CHECK_DEADLOCK FALSE
CFG

cat >"${L4_DIR}/anticheat/counter.qnt" <<'QUINT'
module counter {
  var x: int
  action init = x' = 0
  val inv = x >= 0
}
QUINT

cat >"${L4_DIR}/anticheat/Demo.lean" <<'LEAN'
theorem cheated (n : Nat) : n = n := by
  sorry
LEAN

cat >"${L4_DIR}/anticheat/Demo.dfy" <<'DAFNY'
method {:verify false} Skipped(x: int) returns (y: int)
{
  y := x;
}
DAFNY

parse_check()
{
  local lib="$1" lang="$2" file="$3" expected="$4"
  local tree=""
  tree="$(tree-sitter parse --lib-path "${lib}" --lang-name "${lang}" "${file}")"
  grep -Fq "${expected}" <<<"${tree}" || fail "tree-sitter parse ${lang} missing ${expected}"
  if grep -Eq '\((ERROR|MISSING)' <<<"${tree}"
  then
    fail "tree-sitter parse ${lang} had ERROR/MISSING on ${file}"
  fi
}

parse_check "${TS_TLAPLUS_LIB}" "tlaplus" "${L4_DIR}/anticheat/Counter.tla" "(module"
parse_check "${TS_CFG_LIB}" "tlaplus_cfg" "${L4_DIR}/anticheat/Counter.cfg" "(check_deadlock"
parse_check "${TS_QUINT_LIB}" "quint" "${L4_DIR}/anticheat/counter.qnt" "(module_definition"
parse_check "${TS_LEAN_LIB}" "lean" "${L4_DIR}/anticheat/Demo.lean" "(theorem"
parse_check "${TS_DAFNY_LIB}" "dafny" "${L4_DIR}/anticheat/Demo.dfy" "(method_decl"

clean_json="${L4_DIR}/clean.json"
ast-grep scan --config "${L4_DIR}/sgconfig.yml" --custom-languages allow --json "${L4_DIR}/clean" >"${clean_json}"
jq -e 'length == 0' "${clean_json}" >/dev/null || fail "Expected 0 ast-grep findings on clean fixtures: $(cat "${clean_json}")"

anti_json="${L4_DIR}/anticheat.json"
ast-grep scan --config "${L4_DIR}/sgconfig.yml" --custom-languages allow --json "${L4_DIR}/anticheat" >"${anti_json}"
jq -e '
  ([.[].ruleId] | sort | unique) == [
    "cfg-check-deadlock-false",
    "dafny-verify-false",
    "lean-sorry",
    "quint-action",
    "tlaplus-assume"
  ]
' "${anti_json}" >/dev/null || fail "Unexpected ast-grep anticheat rule matches: $(cat "${anti_json}")"
printf '  [OK] 5 Tree-sitter grammars verified via tree-sitter parse and ast-grep --custom-languages allow\n'

# ============================================================================
# Global Dotfile & Network Isolation Audit
# ============================================================================
printf '==> Auditing isolated HOME for unexpected dotfile mutations\n'
[[ ! -e "${DNS_LOG}" ]] || fail "Unexpected DNS lookup recorded: $(cat "${DNS_LOG}")"

forbidden_paths=(
  "${E2E_HOME}/.tlaplus"
  "${E2E_HOME}/.claude"
  "${E2E_HOME}/.claude.json"
  "${E2E_HOME}/.codex"
  "${E2E_HOME}/.gemini"
  "${E2E_HOME}/.config"
  "${E2E_HOME}/.homebrew"
  "${E2E_HOME}/.sigstore"
)
for p in "${forbidden_paths[@]}"
do
  if [[ -e "${p}" ]]
  then
    fail "Unexpected dotfile/config created in isolated HOME: ${p}"
  fi
done

printf '  [OK] Zero unexpected DNS lookups and zero forbidden dotfile mutations in isolated HOME\n'
printf '==> All 15 artagon/formal formulae passed E2E verification!\n'
