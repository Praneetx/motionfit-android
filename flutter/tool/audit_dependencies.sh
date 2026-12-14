#!/usr/bin/env bash
# Fails when a direct dependency or the Android manifest looks like networking,
# analytics, ads or crash reporting. Run from flutter/.
set -euo pipefail

banned_packages=(
  firebase
  sentry
  datadog
  amplitude
  mixpanel
  segment
  appsflyer
  adjust
  facebook
  google_mobile_ads
  unity_ads
  applovin
  ironsource
  http
  dio
  retrofit
  chopper
  graphql
  web_socket_channel
  socket_io
  mqtt
  connectivity_plus
  google_maps
  mapbox
  location
  geolocator
)

failed=0
for pkg in "${banned_packages[@]}"; do
  if grep -Eq "^[[:space:]]+${pkg}(_[a-z_]+)?:" pubspec.yaml; then
    echo "ERROR: banned dependency in pubspec.yaml: $pkg" >&2
    failed=1
  fi
done

if grep -Rq "android.permission.INTERNET" android/app/src/main/AndroidManifest.xml; then
  echo "ERROR: INTERNET permission present in main AndroidManifest.xml" >&2
  failed=1
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi

echo "OK: no network/analytics/crash/ads dependencies in pubspec.yaml and no INTERNET permission."
