#!/usr/bin/env bash
# Usage: ./check-arch.sh image[:tag] [image2 ...]
# Reports whether each image publishes a linux/arm64 variant.
set -euo pipefail
[ $# -eq 0 ] && { echo "usage: $0 image[:tag] ..."; exit 1; }
for img in "$@"; do
  plats=$(docker buildx imagetools inspect "$img" --format '{{range .Manifest.Manifests}}{{.Platform.Architecture}} {{end}}' 2>/dev/null || true)
  if [ -z "$plats" ]; then
    arch=$(docker buildx imagetools inspect "$img" --raw 2>/dev/null | grep -o '"architecture":"[^"]*"' | head -1 | cut -d'"' -f4 || true)
    plats=${arch:-unknown}
  fi
  if echo "$plats" | grep -qw arm64; then printf "%-40s arm64: YES  (%s)\n" "$img" "$plats"
  else printf "%-40s arm64: NO   (%s) -> will run emulated\n" "$img" "$plats"; fi
done
