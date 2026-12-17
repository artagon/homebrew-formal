#!/bin/bash
# Target contract: macOS /bin/bash 3.2+ helper compiling the JVM DNS-spy JAR.
set -euo pipefail

if [[ $# -ne 1 ]]
then
  printf 'usage: %s <output-jar-path>\n' "$0" >&2
  exit 64
fi

OUT_JAR="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/net-spy-build.XXXXXX")"
cleanup()
{
  rm -rf -- "${WORK_DIR}" || true
}
trap cleanup EXIT

mkdir -p "${WORK_DIR}/classes/META-INF/services"
javac --release 18 -d "${WORK_DIR}/classes" \
  "${SCRIPT_DIR}/src/artagon/netspy/NetSpyResolverProvider.java"
cp "${SCRIPT_DIR}/META-INF/services/java.net.spi.InetAddressResolverProvider" \
  "${WORK_DIR}/classes/META-INF/services/java.net.spi.InetAddressResolverProvider"

mkdir -p "$(dirname "${OUT_JAR}")"
jar cf "${OUT_JAR}" -C "${WORK_DIR}/classes" .
