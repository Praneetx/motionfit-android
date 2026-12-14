#!/usr/bin/env bash
# Verifies that the release build does not request network or location access.
# Usage: tool/check_release_manifest.sh (run from flutter/)
set -euo pipefail

shopt -s globstar nullglob
manifests=(
  build/app/intermediates/merged_manifests/release/**/AndroidManifest.xml
  build/app/intermediates/merged_manifest/release/**/AndroidManifest.xml
)

found=0
failed=0
for manifest in "${manifests[@]}"; do
  [ -f "$manifest" ] || continue
  found=1
  echo "Checking $manifest"
  for forbidden in \
    android.permission.INTERNET \
    android.permission.ACCESS_NETWORK_STATE \
    android.permission.ACCESS_WIFI_STATE \
    android.permission.ACCESS_FINE_LOCATION \
    android.permission.ACCESS_COARSE_LOCATION \
    android.permission.ACCESS_BACKGROUND_LOCATION; do
    if grep -q "$forbidden" "$manifest"; then
      echo "ERROR: forbidden permission in release manifest: $forbidden" >&2
      failed=1
    fi
  done
  echo "Permissions found in release manifest:"
  grep -o 'android.permission.[A-Z_]*' "$manifest" | sort -u || true
done

if [ "$found" -eq 0 ]; then
  echo "ERROR: no merged release AndroidManifest.xml found (build the release APK first)" >&2
  exit 1
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi

echo "OK: release manifest is free of network and location permissions."
