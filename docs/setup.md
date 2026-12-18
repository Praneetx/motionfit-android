# Setup

How to build and run Motionfit from a clean machine. The app is the Flutter +
drift project in `flutter/`.

## Flutter app (Android + iOS)

| Tool | Version used |
|---|---|
| Flutter / Dart | 3.50.3 stable / 3.14.3 |
| JDK | 17 or newer (built with Android Studio JBR, JDK 25) |
| Android SDK platform | `android-37` (`compileSdk 37`) |
| `minSdk` / `targetSdk` | 26 / 36 |
| Flutter app version | `2.1.0+4` (versionName `2.1.0`, versionCode 4) |
| iOS deployment target | iOS 15.0 (Xcode/macOS required) |

```bash
cd flutter
flutter pub get --enforce-lockfile
flutter analyze
flutter test                    # or: flutter test --exclude-tags golden (goldens are host-specific)
flutter build apk --debug
flutter run -d <device-id>
```

Codegen (Riverpod/Freezed/drift) is committed. If you change a provider, state
class or drift table, regenerate:

```bash
cd flutter
dart run build_runner build --delete-conflicting-outputs
# Windows hosts where Application Control blocks gen_snapshot.exe use:
dart run build_runner build --force-jit
```

Privacy/dependency and release manifest checks and integration smoke:

```bash
cd flutter
bash tool/audit_dependencies.sh
bash tool/check_release_manifest.sh
flutter test integration_test/app_test.dart -d emulator-5554
```

Android SDK location is read from `flutter/android/local.properties` (or
`ANDROID_HOME`). For iOS, open `flutter/ios/Runner.xcworkspace` in Xcode or use
`flutter build ios --release --no-codesign` on macOS.

CI: `.github/workflows/flutter-ci.yml` runs analyze, tests, audits, Android
debug/release builds and macOS iOS no-codesign build. Release artifacts are
produced by `.github/workflows/flutter-release.yml` (manual dispatch or `v*`
tag); on a `v*` tag it also publishes them as a GitHub Release. Release signing
is not configured: Android uses the template debug signing config and iOS
artifacts are unsigned until credentials are added outside the repo.

See [`docs/migration/PARITY.md`](migration/PARITY.md) for the historical parity
matrix, unrun gates and manual release tasks.
