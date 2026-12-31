# Agent-0 (Flutter)

The Flutter rebuild of Agent-0, the offline OPSEC training program.
Same package (`com.abybijo.agent0`), update in place over the native
Kotlin/Compose app at the repository root, which stays untouched until
this version reaches full parity and passes on-device testing.

- Sixteen chapters, 120 briefs, 338 scenario drills, 409 documented
  cases, a quiz bank, and a 100-question final exam — all bundled as
  JSON assets in `assets/data/`, extracted verbatim from the native
  app's content.
- Zero permissions. No INTERNET permission in the manifest, no
  account, no analytics, no ads, no WebView. Progress lives in
  app-private storage on the device only.
- Zero third-party Dart dependencies. Platform needs go through one
  native MethodChannel (`agent0/platform`) in `MainActivity.kt`.

## Build

Flutter 3.50.3, Dart ^3.14.0, Gradle 9.5.0, AGP 9.3.1, JDK 17.
CI (`.github/workflows/flutter.yml`) analyzes, tests, builds debug
APKs for arm64-v8a, armeabi-v7a, x86_64, and universal, and asserts
the merged manifest declares zero permissions.

Debug builds install as `com.abybijo.agent0.debug`, beside the
native app. Release builds sign with the existing Agent-0 keystore
via CI secrets; `android/key.properties` is never committed.
