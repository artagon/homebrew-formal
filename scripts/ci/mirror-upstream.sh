#!/bin/bash
# Target contract: macOS /bin/bash 3.2+ CI script mirroring mutable upstream
# 3-platform release assets (e.g., tlaplus/tlapm 1.6.0-pre) into an immutable
# dated GitHub Release with before/after SHA-256 digest parity verification.
set -euo pipefail

usage()
{
  cat <<'EOF' >&2
usage: mirror-upstream.sh [--dry-run] [--mirror-repo OWNER/REPO] [--upstream-repo OWNER/REPO]
                          [--upstream-tag TAG] [--snapshot-tag TAG] [--out-dir DIR]
                          asset [asset...]
EOF
  exit 64
}

SHA256_OUT=""
sha256_file()
{
  local target="$1"
  if command -v shasum >/dev/null 2>&1
  then
    SHA256_OUT="$(shasum -a 256 "${target}")"
    SHA256_OUT="${SHA256_OUT%% *}"
  elif command -v sha256sum >/dev/null 2>&1
  then
    SHA256_OUT="$(sha256sum "${target}")"
    SHA256_OUT="${SHA256_OUT%% *}"
  else
    printf 'Error: neither shasum nor sha256sum is available.\n' >&2
    exit 127
  fi
}

DRY_RUN=0
MIRROR_REPO="artagon/homebrew-formal"
UPSTREAM_REPO="tlaplus/tlapm"
UPSTREAM_TAG="1.6.0-pre"
SNAPSHOT_TAG=""
OUT_DIR=""
ASSETS=()

while [[ $# -gt 0 ]]
do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --mirror-repo)
      [[ $# -ge 2 ]] || usage
      MIRROR_REPO="$2"
      shift 2
      ;;
    --upstream-repo)
      [[ $# -ge 2 ]] || usage
      UPSTREAM_REPO="$2"
      shift 2
      ;;
    --upstream-tag)
      [[ $# -ge 2 ]] || usage
      UPSTREAM_TAG="$2"
      shift 2
      ;;
    --snapshot-tag)
      [[ $# -ge 2 ]] || usage
      SNAPSHOT_TAG="$2"
      shift 2
      ;;
    --out-dir)
      [[ $# -ge 2 ]] || usage
      OUT_DIR="$2"
      shift 2
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]
      do
        ASSETS+=("$1")
        shift
      done
      ;;
    -h | --help)
      usage
      ;;
    -*)
      printf 'Error: unknown option %s\n' "$1" >&2
      usage
      ;;
    *)
      ASSETS+=("$1")
      shift
      ;;
  esac
done

if [[ "${#ASSETS[@]}" -eq 0 ]]
then
  ASSETS=(
    "tlapm-1.6.0-pre-arm64-darwin.tar.gz"
    "tlapm-1.6.0-pre-aarch64-linux-gnu.tar.gz"
    "tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz"
  )
fi

if [[ -z "${SNAPSHOT_TAG}" ]]
then
  SNAPSHOT_TAG="mirror-tlapm-$(date -u +%Y.%m.%d)"
fi

CLEANUP_DIR=""
if [[ -z "${OUT_DIR}" ]]
then
  CLEANUP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/mirror-upstream.XXXXXX")"
  OUT_DIR="${CLEANUP_DIR}"
fi
cleanup()
{
  if [[ -n "${CLEANUP_DIR}" && -d "${CLEANUP_DIR}" ]]
  then
    rm -rf -- "${CLEANUP_DIR}" || true
  fi
}
trap cleanup EXIT

mkdir -p "${OUT_DIR}"

# Fetch upstream release metadata BEFORE downloading to capture expected digests.
BEFORE_JSON="${OUT_DIR}/upstream-before.json"
AFTER_JSON="${OUT_DIR}/upstream-after.json"
MANIFEST_SHA="${OUT_DIR}/SHA256SUMS"
: >"${MANIFEST_SHA}"

fetch_release_json()
{
  local dest="$1"
  if [[ -n "${MIRROR_UPSTREAM_FIXTURE_DIR:-}" ]]
  then
    cp "${MIRROR_UPSTREAM_FIXTURE_DIR}/release.json" "${dest}"
  else
    gh api "repos/${UPSTREAM_REPO}/releases/tags/${UPSTREAM_TAG}" >"${dest}"
  fi
}

download_asset()
{
  local url="$1"
  local dest="$2"
  local name="$3"
  if [[ -n "${MIRROR_UPSTREAM_FIXTURE_DIR:-}" ]]
  then
    cp "${MIRROR_UPSTREAM_FIXTURE_DIR}/${name}" "${dest}"
  else
    curl -fsSL --retry 3 --retry-delay 2 -o "${dest}" "${url}"
  fi
}

fetch_release_json "${BEFORE_JSON}"
UPSTREAM_PUBLISHED="$(jq -er '.published_at // .created_at' "${BEFORE_JSON}")"
UPSTREAM_TARGET="$(jq -er '.target_commitish // "unknown"' "${BEFORE_JSON}")"

for asset in "${ASSETS[@]}"
do
  before_digest="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .digest // ""' "${BEFORE_JSON}")"
  asset_url="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .browser_download_url' "${BEFORE_JSON}")"
  dest_file="${OUT_DIR}/${asset}"
  download_asset "${asset_url}" "${dest_file}" "${asset}"
  sha256_file "${dest_file}"
  actual_sha="${SHA256_OUT}"

  if [[ -n "${before_digest}" ]]
  then
    expected_sha="${before_digest#sha256:}"
    if [[ "${actual_sha}" != "${expected_sha}" ]]
    then
      printf 'Error: digest mismatch for %s (api=%s actual=%s)\n' "${asset}" "${expected_sha}" "${actual_sha}" >&2
      exit 1
    fi
  fi
  printf '%s  %s\n' "${actual_sha}" "${asset}" >>"${MANIFEST_SHA}"
done

# Re-query upstream release metadata AFTER all downloads to detect mid-flight
# rolling-tag mutations.
fetch_release_json "${AFTER_JSON}"
for asset in "${ASSETS[@]}"
do
  before_digest="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .digest // ""' "${BEFORE_JSON}")"
  after_digest="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .digest // ""' "${AFTER_JSON}")"
  before_updated="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .updated_at // ""' "${BEFORE_JSON}")"
  after_updated="$(jq -er --arg n "${asset}" '.assets[] | select(.name == $n) | .updated_at // ""' "${AFTER_JSON}")"
  if [[ "${before_digest}" != "${after_digest}" || "${before_updated}" != "${after_updated}" ]]
  then
    printf 'Error: upstream rolling release mutated during download for %s\n' "${asset}" >&2
    exit 1
  fi
done

NOTES_FILE="${OUT_DIR}/RELEASE_NOTES.md"
MANIFEST_TEXT="$(cat "${MANIFEST_SHA}")"
cat >"${NOTES_FILE}" <<EOF
Immutable dated mirror snapshot of \`${UPSTREAM_REPO}\` tag \`${UPSTREAM_TAG}\`.

- **Upstream published:** \`${UPSTREAM_PUBLISHED}\`
- **Upstream target:** \`${UPSTREAM_TARGET}\`
- **Snapshot tag:** \`${SNAPSHOT_TAG}\`
- **Before/after release metadata parity:** verified

\`\`\`text
${MANIFEST_TEXT}
\`\`\`
EOF

if [[ "${DRY_RUN}" -eq 1 ]]
then
  printf 'Dry-run verified %d assets for %s -> %s (%s)\n' \
    "${#ASSETS[@]}" "${UPSTREAM_REPO}@${UPSTREAM_TAG}" "${MIRROR_REPO}" "${SNAPSHOT_TAG}"
  cat "${MANIFEST_SHA}"
  exit 0
fi

if gh release view "${SNAPSHOT_TAG}" --repo "${MIRROR_REPO}" >/dev/null 2>&1
then
  printf 'Error: snapshot release %s already exists in %s (refusing to overwrite immutable mirror).\n' \
    "${SNAPSHOT_TAG}" "${MIRROR_REPO}" >&2
  exit 1
fi

UPLOAD_FILES=()
for asset in "${ASSETS[@]}"
do
  UPLOAD_FILES+=("${OUT_DIR}/${asset}")
done
UPLOAD_FILES+=("${MANIFEST_SHA}")

gh release create "${SNAPSHOT_TAG}" \
  --repo "${MIRROR_REPO}" \
  --title "${SNAPSHOT_TAG} (${UPSTREAM_REPO} ${UPSTREAM_TAG} snapshot)" \
  --notes-file "${NOTES_FILE}" \
  "${UPLOAD_FILES[@]}"
