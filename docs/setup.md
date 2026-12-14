# Setup

How to build and run Motionfit from a clean machine. The current app is the
Flutter + drift project in `flutter/`; the legacy native Android project at the
repository root is kept until parity sign-off.

## Flutter app (Android + iOS)

| Tool | Version used |
|---|---|
| Flutter / Dart | 3.50.3 stable / 3.14.3 |
| JDK | 17 or newer (built with Android Studio JBR, JDK 25) |
| Android SDK platform | `android-37` (`compileSdk 37`) |
| `minSdk` / `targetSdk` | 26 / 36 |
| Flutter app version | `2.0.0+3` (versionName `2.0.0`, versionCode 3) |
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
tag). Release signing is not configured: Android uses the template debug signing
config and iOS artifacts are unsigned until credentials are added outside the
repo.

See [`docs/migration/PARITY.md`](migration/PARITY.md) for the parity matrix,
unrun gates and manual release tasks.

## Legacy native Android setup

How to build and run the retained native Android app (`app/`).

### Tools

| Tool | Version used |
|---|---|
| JDK | 17 or newer (built with the Android Studio JBR, JDK 25) |
| Gradle | 9.6.0 (via the bundled wrapper — do not install Gradle by hand) |
| Android Gradle Plugin | 9.4.0 |
| Android SDK platform | `android-37` (`compileSdk 37`) |
| Android build-tools | 36.0.0 |
| `minSdk` / `targetSdk` | 26 / 36 |
| App version | `2.0.0` (versionCode 2) |

## JDK

Install a JDK 17 or newer. If `java` is not on your `PATH`, point Gradle at one:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
```

Kotlin is compiled by AGP's built-in Kotlin support, so no separate Kotlin plugin is
applied.

## Android SDK

The SDK location is read from `local.properties` (machine-specific, not committed):

```
sdk.dir=C:/Users/<you>/AppData/Local/Android/Sdk
```

Alternatively set `ANDROID_HOME`. You need platform `android-37` and `platform-tools`.

## Emulator or device

```powershell
& "$env:ANDROID_HOME\platform-tools\adb.exe" devices
```

Start an emulator from Android Studio's Device Manager, or use a physical device with
USB debugging enabled. Android 8.0 (API 26) or newer is required.

## Build and run

```powershell
# Debug APK
.\gradlew.bat assembleDebug

# Install and launch
& "$env:ANDROID_HOME\platform-tools\adb.exe" install -r app\build\outputs\apk\debug\app-debug.apk
& "$env:ANDROID_HOME\platform-tools\adb.exe" shell am start -n io.github.praneetx.motionfit/.activities.MainActivity
```

Output APK: `app\build\outputs\apk\debug\app-debug.apk`.

On macOS/Linux, use `./gradlew assembleDebug`.

## Tests

```powershell
.\gradlew.bat :app:testDebugUnitTest            # JVM unit tests
.\gradlew.bat :app:connectedDebugAndroidTest    # instrumented tests (needs a device)
.\gradlew.bat :app:assembleDebugAndroidTest     # compile-only without a device
.\gradlew.bat :app:lintDebug                    # Android lint

# Macrobenchmark (com.android.test module; needs an API 28+ device/emulator)
.\gradlew.bat :benchmark:assembleBenchmark
.\gradlew.bat :benchmark:connectedBenchmarkAndroidTest
```

The ViewModel flow tests drive in-memory Room through Robolectric, so the first unit
test run downloads Robolectric's Android runtime from Maven Central.

Reports: `app\build\reports\tests\testDebugUnitTest\index.html`,
`app\build\reports\lint-results-debug.html`, and
`app\build\outputs\androidTest-results\connected\debug\`.

## Release build (not configured yet)

The `release` build type enables R8; the separate `benchmark` build type reuses the
release settings with debug signing so Macrobenchmark can install it. There is no
production keystore in this repository. Before publishing:

1. Create a keystore and a `keystore.properties` (already git-ignored).
2. Add a `release` signing config in `app/build.gradle.kts`.
3. Test the R8-shrunk build on a device.

## Opening in Android Studio

**File → Open** → choose the project folder → let Gradle sync → select the `app`
configuration and Run.
