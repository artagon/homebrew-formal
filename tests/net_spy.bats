#!/usr/bin/env bats
# Isolated Bash 3.2 and Bash 5+ verification suite for E1.6:
# canonical 3-method ExecutionStatisticsCollector telemetry patch, digest,
# and offline JVM InetAddressResolverProvider DNS-spy harness.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd -P)"
  export REPO_ROOT

  if ! command -v java >/dev/null 2>&1 || ! command -v javac >/dev/null 2>&1 || ! command -v jar >/dev/null 2>&1; then
    echo "JDK (java, javac, jar >= 18) is required for net_spy.bats" >&2
    return 1
  fi

  SPY_BUILD_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/net-spy-suite.XXXXXX")"
  export SPY_BUILD_ROOT
  export NET_SPY_JAR="${SPY_BUILD_ROOT}/net-spy.jar"
  /bin/bash "${REPO_ROOT}/tests/helpers/net-spy/build-spy-jar.sh" "${NET_SPY_JAR}"
}

teardown_file() {
  if [[ -n "${SPY_BUILD_ROOT:-}" && -d "${SPY_BUILD_ROOT}" ]]; then
    rm -rf -- "${SPY_BUILD_ROOT}" || true
  fi
}

setup() {
  TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/net-spy-case.XXXXXX")"
  export TEST_ROOT
}

teardown() {
  if [[ -n "${TEST_ROOT:-}" && -d "${TEST_ROOT}" ]]; then
    rm -rf -- "${TEST_ROOT}" || true
  fi
}

build_probe_classes() {
  local mode="$1"
  local out_dir="$2"
  local rel="tlatools/org.lamport.tlatools/src/util/ExecutionStatisticsCollector.java"
  local src_tree="${out_dir}/src-tree"
  mkdir -p "${src_tree}/$(dirname "${rel}")" "${out_dir}/classes"
  cp "${REPO_ROOT}/tests/helpers/net-spy/fixtures/ExecutionStatisticsCollector.java" \
    "${src_tree}/${rel}"

  if [[ "${mode}" == "patched" ]]; then
    (cd "${src_tree}" && patch -p1 --fuzz=0 <"${REPO_ROOT}/patches/tlaplus-disable-telemetry.patch")
  fi

  cat >"${out_dir}/Probe.java" <<'JAVA'
import java.util.HashMap;
import util.ExecutionStatisticsCollector;

public final class Probe {
  public static void main(final String[] args) {
    final String action = args.length > 0 ? args[0] : "all";
    final ExecutionStatisticsCollector esc = new ExecutionStatisticsCollector();
    if ("collect0".equals(action) || "all".equals(action)) {
      ExecutionStatisticsCollector.main(new String[0]);
    }
    if ("isEnabled".equals(action) || "all".equals(action)) {
      System.out.println("IS_ENABLED=" + esc.isEnabled());
    }
    if ("get".equals(action) || "all".equals(action)) {
      System.out.println("SELECTION=" + esc.get());
    }
  }
}
JAVA

  javac --release 11 -d "${out_dir}/classes" "${src_tree}/${rel}" "${out_dir}/Probe.java"
}

@test "E1.6: telemetry patch SHA-256 matches patches/tlaplus-disable-telemetry.patch.sha256" {
  (
    cd "${REPO_ROOT}/patches"
    if command -v shasum >/dev/null 2>&1; then
      shasum -a 256 -c tlaplus-disable-telemetry.patch.sha256
    else
      sha256sum -c tlaplus-disable-telemetry.patch.sha256
    fi
  )
}

@test "E1.6 positive control: DNS-spy catches tlaplus-execution-stats-collection01 on unpatched collect0() and isEnabled()" {
  local work="${TEST_ROOT}/unpatched"
  build_probe_classes "unpatched" "${work}"

  local log_c0="${TEST_ROOT}/c0.log"
  run env -u TLAPLUS_ENABLE_STATS ARTAGON_NET_SPY_LOG="${log_c0}" \
    java -Duser.home="${TEST_ROOT}/empty-home" \
    -cp "${NET_SPY_JAR}:${work}/classes" Probe collect0
  [ "${status}" -eq 0 ]
  [ -f "${log_c0}" ]
  grep -Fq "LOOKUP_NAME tlaplus-execution-stats-collection01" "${log_c0}"

  local log_en="${TEST_ROOT}/en.log"
  run env -u TLAPLUS_ENABLE_STATS ARTAGON_NET_SPY_LOG="${log_en}" \
    java -Duser.home="${TEST_ROOT}/empty-home" \
    -cp "${NET_SPY_JAR}:${work}/classes" Probe isEnabled
  [ "${status}" -eq 0 ]
  [ -f "${log_en}" ]
  grep -Fq "LOOKUP_NAME tlaplus-execution-stats-collection01" "${log_en}"
}

@test "E1.6 patched control: collect0(), isEnabled(), and get() emit zero DNS hits in empty HOME by default" {
  local work="${TEST_ROOT}/patched"
  build_probe_classes "patched" "${work}"

  local log_file="${TEST_ROOT}/patched.log"
  run env -u TLAPLUS_ENABLE_STATS ARTAGON_NET_SPY_LOG="${log_file}" \
    java -Duser.home="${TEST_ROOT}/empty-home" \
    -cp "${NET_SPY_JAR}:${work}/classes" Probe all
  [ "${status}" -eq 0 ]
  [[ "${output}" == *"IS_ENABLED=false"* ]]
  [[ "${output}" == *"SELECTION=NO_STATISTICS"* ]]
  [ ! -s "${log_file}" ]
}

@test "E1.6 patched opt-in: TLAPLUS_ENABLE_STATS=1 re-enables lookup while NO_STATISTICS in esc.txt still suppresses collect0()" {
  local work="${TEST_ROOT}/optin"
  build_probe_classes "patched" "${work}"

  local log_on="${TEST_ROOT}/optin.log"
  run env TLAPLUS_ENABLE_STATS=1 ARTAGON_NET_SPY_LOG="${log_on}" \
    java -Duser.home="${TEST_ROOT}/empty-home" \
    -cp "${NET_SPY_JAR}:${work}/classes" Probe collect0
  [ "${status}" -eq 0 ]
  [ -f "${log_on}" ]
  grep -Fq "LOOKUP_NAME tlaplus-execution-stats-collection01" "${log_on}"

  local optout_home="${TEST_ROOT}/optout-home"
  mkdir -p "${optout_home}/.tlaplus"
  printf 'NO_STATISTICS\n' >"${optout_home}/.tlaplus/esc.txt"

  local log_optout="${TEST_ROOT}/optout.log"
  run env TLAPLUS_ENABLE_STATS=1 ARTAGON_NET_SPY_LOG="${log_optout}" \
    java -Duser.home="${optout_home}" \
    -cp "${NET_SPY_JAR}:${work}/classes" Probe collect0
  [ "${status}" -eq 0 ]
  [ ! -s "${log_optout}" ]
}
