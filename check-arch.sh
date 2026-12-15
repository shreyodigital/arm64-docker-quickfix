#!/usr/bin/env bash
# check-arch.sh: report which Docker images publish a linux/arm64 variant.
# Images without one run under QEMU emulation on Arm machines (slow).
#
# Usage:
#   ./check-arch.sh image[:tag] [image2 ...]
#   ./check-arch.sh -f docker-compose.yml [-f override.yml]
#
# Exit code: 0 if every image has arm64, 1 if any will run emulated, 2 on usage error.
set -euo pipefail

usage() { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

images=()
compose_files=()
while [ $# -gt 0 ]; do
  case "$1" in
    -f|--file) [ $# -ge 2 ] || usage; compose_files+=("$2"); shift 2 ;;
    -h|--help) usage ;;
    *) images+=("$1"); shift ;;
  esac
done

if [ ${#compose_files[@]} -gt 0 ]; then
  args=()
  for f in "${compose_files[@]}"; do
    [ -f "$f" ] || { echo "error: $f not found" >&2; exit 2; }
    args+=(-f "$f")
  done
  if docker compose "${args[@]}" config --images >/dev/null 2>&1; then
    # Compose v2 resolves variables, extends and overrides for us.
    while IFS= read -r img; do [ -n "$img" ] && images+=("$img"); done \
      < <(docker compose "${args[@]}" config --images | sort -u)
  else
    # Fallback: plain `image:` lines (no variable interpolation).
    while IFS= read -r img; do [ -n "$img" ] && images+=("$img"); done \
      < <(grep -hE '^[[:space:]]*image:' "${compose_files[@]}" \
          | sed -E 's/^[[:space:]]*image:[[:space:]]*//; s/["'\'']//g; s/[[:space:]]+#.*$//' | sort -u)
  fi
fi

[ ${#images[@]} -gt 0 ] || usage

emulated=0
for img in "${images[@]}"; do
  plats=$(docker buildx imagetools inspect "$img" \
    --format '{{range .Manifest.Manifests}}{{.Platform.Architecture}} {{end}}' 2>/dev/null || true)
  if [ -z "${plats// /}" ]; then
    # Single-arch image (no manifest list): read the config architecture.
    arch=$(docker buildx imagetools inspect "$img" --raw 2>/dev/null \
      | grep -o '"architecture":"[^"]*"' | head -1 | cut -d'"' -f4 || true)
    plats=${arch:-unknown}
  fi
  plats=$(echo "$plats" | tr ' ' '\n' | grep -vE '^(unknown)?$' | sort -u | tr '\n' ' ' || true)
  if echo "$plats" | grep -qw arm64; then
    printf "%-45s arm64: YES  (%s)\n" "$img" "${plats% }"
  elif [ -z "${plats// /}" ]; then
    printf "%-45s arm64: ?    (not found in registry: local build or private image?)\n" "$img"
  else
    printf "%-45s arm64: NO   (%s) -> will run emulated\n" "$img" "${plats% }"
    emulated=1
  fi
done
exit $emulated
