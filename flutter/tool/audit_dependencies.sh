#!/usr/bin/env bash
# Fails when a dependency or platform manifest looks like networking,
# analytics, ads, crash reporting, location or health data collection.
# Run from flutter/.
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

if ! command -v dart >/dev/null 2>&1; then
  echo "ERROR: dart is required to audit the production dependency graph" >&2
  exit 1
fi
prod_deps="$(dart pub deps --no-dev --style=compact)"
for pkg in "${banned_packages[@]}"; do
  if printf '%s\n' "$prod_deps" | grep -Eq "^- ${pkg}(_[a-z0-9]+)*([[:space:]]|$)"; then
    echo "ERROR: banned transitive production dependency: $pkg" >&2
    failed=1
  fi
done

main_manifest="android/app/src/main/AndroidManifest.xml"
for perm in \
  INTERNET \
  ACCESS_NETWORK_STATE \
  ACCESS_WIFI_STATE \
  ACCESS_FINE_LOCATION \
  ACCESS_COARSE_LOCATION \
  ACCESS_BACKGROUND_LOCATION; do
  if grep -q "android.permission.${perm}" "$main_manifest"; then
    echo "ERROR: ${perm} present in main AndroidManifest.xml" >&2
    failed=1
  fi
done

privacy_manifest="ios/Runner/PrivacyInfo.xcprivacy"
if [ ! -f "$privacy_manifest" ]; then
  echo "ERROR: missing iOS privacy manifest: $privacy_manifest" >&2
  failed=1
else
  compact_privacy="$(tr -d '\r\n\t ' < "$privacy_manifest")"
  if ! printf '%s' "$compact_privacy" | grep -q '<key>NSPrivacyTracking</key><false/>'; then
    echo "ERROR: iOS privacy manifest must declare NSPrivacyTracking=false" >&2
    failed=1
  fi
  if ! printf '%s' "$compact_privacy" | grep -q '<key>NSPrivacyTrackingDomains</key><array/>'; then
    echo "ERROR: iOS privacy manifest must declare no tracking domains" >&2
    failed=1
  fi
  if ! printf '%s' "$compact_privacy" | grep -q '<key>NSPrivacyCollectedDataTypes</key><array/>'; then
    echo "ERROR: iOS privacy manifest must declare no collected data" >&2
    failed=1
  fi
fi

info_plist="ios/Runner/Info.plist"
if ! grep -q '<key>NSMotionUsageDescription</key>' "$info_plist"; then
  echo "ERROR: Info.plist must explain the CoreMotion step-counting usage" >&2
  failed=1
fi
for key in \
  NSLocationWhenInUseUsageDescription \
  NSLocationAlwaysAndWhenInUseUsageDescription \
  NSLocationAlwaysUsageDescription \
  NSUserTrackingUsageDescription \
  NSHealthShareUsageDescription \
  NSHealthUpdateUsageDescription \
  UIBackgroundModes; do
  if grep -q "<key>${key}</key>" "$info_plist"; then
    echo "ERROR: unexpected privacy-sensitive key in Info.plist: ${key}" >&2
    failed=1
  fi
done

if [ "$failed" -ne 0 ]; then
  exit 1
fi

echo "OK: production dependencies, Android permissions and iOS privacy declarations are offline-only."
