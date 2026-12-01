## 7.5.1

- Internal restructure of the Dart code into clear layers, with stricter
  analysis and an architecture test. No API or behavior change.
- The example app keeps its texts in typed constants and uses
  `material_ui` 1.12.0.

## 7.5.0

- **Harder to bypass:** root, hook and debugger checks also run in native
  code that queries the operating system directly, so hiding them takes
  more than hooking the usual system APIs. The Android library grows by
  about 10 KB per architecture and supports 16 KB memory pages.
- **Android 11+:** root, hook and mock-location apps are detected again.
  The plugin now declares those package names in `<queries>`, so the
  checks no longer depend on `QUERY_ALL_PACKAGES`.
- **Frida 15+ detection:** `Threat.hook` recognises a running
  `frida-server` on current Frida releases (iOS and Android). An unrelated
  local service on a common port no longer triggers it.
- `Threat.multiInstance` on Android fires only when the app itself runs
  inside a cloner, not when a cloner app is merely installed.
- Fewer false positives in `Threat.hook` on Android from libraries whose
  names only resemble hooking frameworks.
- iOS simulator: `Threat.root` no longer reports the host Mac, and
  `Threat.debug` fires only when a debugger is attached. Use
  `Threat.emulator` to detect the simulator.

## 7.4.0

- **New threat: screen recording** (`Threat.screenRecording`, iOS and
  Android 15+). Fires while the screen is recorded, mirrored or captured,
  so you can hide sensitive content.
- **New threat: untrusted accessibility** (`Threat.untrustedAccessibility`,
  Android). Fires when an accessibility service is enabled from an app
  that is neither part of the system nor installed from a trusted store,
  the way banking malware takes over the screen.
- **Overlay protection** with `FlutterRasp.blockOverlays(true)` (Android
  12+): hides other apps' windows drawn over yours to stop tapjacking.
- `Threat.locationSpoofing` now works on iOS 15+ when the app already
  uses location and has permission. The plugin never requests it.
- New `ThreatCallback.onScreenRecording` and `onUntrustedAccessibility`,
  `RaspResult.isScreenRecorded` and `hasUntrustedAccessibility`, and the
  matching `FlutterRasp` check methods.
- None of the new threats is part of a `ThreatPolicy` preset.
- The Android plugin declares two normal permissions, granted at
  install (`DETECT_SCREEN_RECORDING`, `HIDE_OVERLAY_WINDOWS`), and a
  `<queries>` entry limited to accessibility services.
- CI runs formatting, analysis, unit tests and package validation on
  every push.

> **Note:** `Threat` has two new values. An exhaustive `switch` over
> `Threat` without a default branch needs the new cases.

## 7.3.0

- Require Flutter 3.50+ and Dart 3.14+ for the plugin and the example.
- Upgrade Android builds to AGP 9.3.1, Gradle 9.5.0, and Kotlin 2.4.20.
- Rebuild the native core artifacts with the new toolchain; plugin, example,
  and native core are aligned on version `7.3.0`.
- Update Pigeon to `^30.0.4` and the example's `material_ui` to `^1.11.1`.

### Security and bug fixes

- **iOS repackaging check now compares the bundle ID and team ID.** The
  values configured in `IosRaspConfig` were never compared. Builds
  signed by Apple (App Store, TestFlight) are unaffected; development, ad
  hoc, enterprise and re-signed builds are now checked, so make sure
  `teamId` and `bundleIds` match every build you ship.
- **iOS `Threat.trustedInstall` now works.** It flags cracked copies of
  App Store and TestFlight builds; before, it never fired on iOS.
- Android `Threat.multiInstance` no longer fires just because a
  manufacturer's secure folder or dual-app feature (Samsung Secure Folder,
  Huawei App Twin, ColorOS and vivo dual apps) or Island is installed. An
  app running inside them is still detected.
- The threats in `ThreatPolicy.exitThreats` are always monitored, even when
  they are missing from `RaspConfig.enabledThreats`, so the policy you
  configure is always enforced.
- Plain remote certificates must be downloaded over `https`; encrypted
  certificates can still use `http`.
- Encrypted certificates with an out-of-range PBKDF2 iteration count are
  rejected instead of stalling decryption.
- The reporter pins every certificate in `pinnedCertPem` (chains and
  several concatenated files). A `pinnedCertPem` without a valid
  certificate now fails with `RaspErrorCode.invalidCertificateFormat` on
  both platforms, instead of reporting without pinning on iOS.
- `FlutterRasp.dispose()` also disposes the reporter started by
  `initialize(reporter:)`, so initializing again no longer throws.
- Queued reports are delivered as soon as the endpoint is reachable again,
  instead of waiting for the next launch.
- Screen-capture blocking is re-applied when Android recreates the
  Activity, and `isScreenCaptureBlocked()` only returns `true` once the
  protection is in place on iOS.
- Fixed a possible iOS crash when the reporter was disposed while
  delivering queued reports.
- Reporter setup no longer blocks the Android main thread.
- Termination logs are only written in debug builds.
- In debug builds, a warning is printed when Android repackaging detection
  has no signing hashes configured.

## 7.2.0

- Migrate the plugin and example to built-in Kotlin; require Dart 3.12+.
- Upgrade Android builds to AGP 9.0.1, Gradle 9.1.0, and Kotlin 2.3.20.

- **Breaking:** remove CocoaPods support; iOS integration now requires Swift
  Package Manager, Flutter 3.44+, and iOS 15+.
- Migrate the example to the standalone `material_ui` package, requiring
  Flutter 3.47+ and Dart 3.13+.
- Update `flutter_secure_storage` to `^11.2.0` and Pigeon to `^29.0.2`.
- Align the plugin, example, and native core artifacts on version `7.2.0`.

## 7.1.1

- Bump package `flutter_secure_storage` to ">=10.0.0 <12.0.0".

## 7.1.0

- **New threat: device binding** (`Threat.deviceBinding`), on Android and
  iOS. Detects that the app is running with data that belongs to a
  different device (backup restore, device transfer, or data cloning) —
  also known as "app lifted". Listen with
  `ThreatCallback.onDeviceBinding`, or check on demand with
  `FlutterRasp.isDeviceBindingCompromised()` and
  `RaspResult.isDeviceBindingCompromised`.
  - Not part of any `ThreatPolicy` preset: moving to a new phone is a
    legitimate flow. Respond with re-authentication instead of
    terminating the app.
- Upgraded `pointycastle` to `^4.0.0`. If your app also depends on
  pointycastle directly, bump it to 4.x.
- Upgraded tooling to Pigeon 27.

## 7.0.0

- **SSL pinning, simpler and faster.** Three methods:
  - `createContext()` / `createHttpClient()` — local certificate,
    plain or encrypted.
  - `downloadCertificate(RemoteCertificateConfig)` — downloads the
    certificate from your endpoint (plain or encrypted, depending on
    the file and `passphrase`) and always replaces the stored copy.
  - `createRemoteContext()` / `createRemoteHttpClient()` — build
    pinned clients synchronously from the downloaded certificate.
- **Breaking:** `onFetchRemote` was removed — use
  `downloadCertificate()` instead. `clearStoredCertificate()` is now
  `clearRemoteCertificate(RemoteCertificateConfig)`.
- Example app updated with the new SSL pinning flow.

## 6.2.0

- **Faster app startup.** `initialize()` now returns in milliseconds;
  the first security scan runs in the background with the same
  enforcement — exit threats still terminate the app and detected
  threats still reach your callbacks. Most noticeable on older Android
  devices.
  - Gate security-sensitive flows on your threat callback (or an
    explicit `scanAll()`) rather than on `initialize()` returning.
- Enabling the reporter adds no startup cost.
- SSL pinning no longer blocks the UI while preparing the pinned client.
- More reliable delivery of reports queued while offline.
- Lower overhead from real-time monitoring, especially on low-end
  devices.

## 6.1.3

- `trustedInstall` is no longer part of the `ThreatPolicy.low` / `medium`
  / `high` presets' exit threats. It is still detected and reported; some
  install channels (sideload, Firebase App Distribution) don't always
  expose the installer package name, so it's better suited to telemetry.
  Add `Threat.trustedInstall` to a custom `ThreatPolicy` to keep it as an
  exit threat.
- Docs: recommend validating Android app integrity via `repackaging` +
  `AndroidRaspConfig.signingCertHashes`.

## 6.1.2

- Fix Android `repackaging` false positive when multiple
  `signingCertHashes` are configured. The APK is now valid if its
  signing certificate matches **any** of the configured hashes.

## 6.1.1

- The reporter now ships only security events (detected threats and
  policy-triggered exits) out of the box. Flutter and Dart error
  capture is opt-in via `captureFlutterErrors` / `capturePlatformErrors`.
- SSL pinning on the reporter is optional: pin its HTTP client with
  `pinnedCertPem`, or omit it to use the system's TLS validation.

## 6.1.0

- Reporter payload reshape: `type` → `event`, values renamed to
  actions (`threatsDetected`, `enforcedExit`, `manualCapture`).
- New `crashThreat` field, set only on `enforcedExit`, captures the
  threat that triggered the termination.
- New `policy.exitThreats` section ships the integrator's
  configured exit policy on every report.
- New `device.country` and `network.*` (type + carrier + MCC/MNC
  on Android) for fraud telemetry.
- `app.*` extended with `firstInstallMs`, `lastUpdateMs`,
  `buildType` and `abi`.
- iOS `app.installer` now classifies into `appStore` / `testFlight`
  / `simulator` / `dev` / `enterprise` / `sideload` / `unknown`.
- Android `app.installer` never null — `sideload` when the OS has
  no installer recorded (adb / unknown sources).
- README rewritten for concision; full field reference table.

## 6.0.1

- Added `SslPinningClient.cachedPem(config)` to retrieve the PEM
  bytes already resolved by the SSL pinning chain (memory → secure
  storage → remote fetch → asset). Forward it to the reporter's
  `pinnedCertPem` to reuse the same certificate without firing a
  second remote fetch.

## 6.0.0

- **New:** built-in security reporter — ships every detected
  threat, policy-triggered exit, and uncaught Dart error to your
  own backend. Enable it by passing a `ReporterConfig` to
  `FlutterRasp.instance.initialize(...)`.
- Reporter features: stable per-device id, JSON schema v1,
  in-memory breadcrumbs, encrypted on-disk queue, optional
  `HMAC-SHA256` payload signing, optional certificate pinning,
  synchronous exit-threat shipping, background retry with
  configurable backoffs.
- Added `RaspReporter.instance` API: `addBreadcrumb`,
  `captureException`, `setUserId`, `flushPending`.
- Example app ships a zero-dependency local mock backend for
  end-to-end validation — see `example/README.md`.

## 5.1.3

- Fixed Firebase App Distribution being flagged as an untrusted install (Android)

## 5.1.2

- Fixed root detection false positives on Samsung One UI and other Android 13+ devices
- Improved Magisk, KernelSU, and APatch detection accuracy (Android)

## 5.1.1

- Added Firebase App Distribution, Vivo, HeyTap, Oppo, and GetApps to the default `supportedStores` list in `AndroidRaspConfig` so apps published through these stores no longer trigger trusted-install warnings out of the box
- Fixed iOS Swift Package Manager integration — `FlutterRaspCore.xcframework` now lives inside the SPM package root so SPM-based hosts can resolve it correctly

## 5.1.0

- Migrated platform communication from manual `MethodChannel`/`EventChannel` to Pigeon for type-safe, generated native bindings

## 5.0.1

- Downgraded `pointycastle` to `^3.9.1` for broader compatibility with existing projects

## 5.0.0

- Added encrypted certificate pinning — encrypt `.pem` files with a passphrase so they can't be extracted from the APK/IPA
- Added remote certificate updates via `onFetchRemote` callback — one config per endpoint, each with independent storage and caching
- Added secure on-device certificate storage via Keychain (iOS) and EncryptedSharedPreferences (Android)
- Added in-memory certificate cache — initialize at app startup for zero-latency on subsequent calls
- Added automatic fallback chain: stored certificate → remote fetch → bundled asset
- Added certificate format validation for `.pem`, `.crt`, `.cer`, and `.enc` files
- Added Certificate Encryptor web tool (`tools/certificate_encryptor/`)

## 4.0.3

- Documentation and README improvements

## 4.0.2

- Fixed VPN detection false positives on physical iOS devices (iOS)

## 4.0.1

- Fixed hook detection false positives on TestFlight builds (iOS)
- Improved hook detection accuracy and reduced false positive surface (iOS)

## 4.0.0

- **Breaking:** Native detection logic is now distributed as pre-compiled binaries instead of source code (Android & iOS)
- Improved plugin security — detection algorithms are obfuscated and protected against reverse engineering

## 3.6.0

- Strengthened root and jailbreak detection with new bypass-resistant techniques (Android & iOS)
- Improved hook detection with runtime memory and thread analysis (Android & iOS)
- Improved debug detection with additional process-level checks (Android & iOS)
- Expanded emulator/simulator detection coverage (Android & iOS)
- Expanded cloner and mock location app databases (Android)

## 3.5.4

- Fixed iOS repackaging false positives caused by generic dylib name matching
- Expanded suspicious dylib detection list based on OWASP MASTG and IOSSecuritySuite (iOS)

## 3.5.3

- `signingCertHashes` now accepts SHA-256 hex with colons directly from Google Play Console (Android)

## 3.5.2

- Skip redundant team ID and bundle ID checks on App Store/TestFlight (iOS)
- Trust App Store and TestFlight as valid install sources (iOS)

## 3.5.1

- Improved TestFlight detection — uses `sandboxReceipt` as sole reliable indicator (iOS)

## 3.5.0

- Fixed repackaging false positives on App Store, TestFlight, and unconfigured builds (Android & iOS)
- Fixed trusted install false positives on TestFlight (iOS)
- Fixed VPN false positives caused by iOS internal `utun` interfaces
- Fixed iOS monitoring not resuming after returning from background
- Improved TestFlight detection — uses `sandboxReceipt` as sole indicator (iOS)
- Improved `TrustedInstallDetector` with `initiatingPackageName` fallback (Android 11+)
- Added `com.apple.developer.team-identifier` fallback for Team ID extraction (iOS)

## 3.4.0

- Removed `deviceBinding` threat — device fingerprinting proved unreliable across OS updates and factory resets

## 3.3.0

- Fixed `ObfuscationDetector` false positives — now inspects internal DEX classes instead of manifest components (Android)
- Fixed R8 build failure on release builds (Android)
- Separated ProGuard consumer rules to avoid side effects on host apps

## 3.2.0

- Added Swift Package Manager support for iOS

## 3.1.2

- Updated README with direct `keytool -exportcert` command for obtaining SHA-256 hash in Base64

## 3.1.1

- Improved SSL pinning documentation — added certificate renewal warning and dartdoc comments
- Updated example app to use `createHttpClient()` across all HTTP clients (dart:io, Dio, package:http)

## 3.1.0

- Separated `adbEnabled` from `developerMode` (Android) — developer mode now checks only developer settings, ADB is detected independently
- Added `deviceBinding` threat — detects device hardware fingerprint changes since first app launch (Android & iOS)
- Added `isAdbEnabled()` and `isDeviceBindingChanged()` check methods
- Updated `ThreatPolicy.high` to include `adbEnabled` and `deviceBinding`
- **Breaking:** Replaced hash-based SSL pinning with PEM-based pinning via `SecurityContext`
- `SslPinningConfig` now takes `certificateAssetPaths` pointing to `.pem` certificate files
- `SslPinningClient.createContext()` returns a `SecurityContext` — use it in any `HttpClient`
- `SslPinningClient.createHttpClient()` returns a ready-to-use `HttpClient` with pinned certificates
- Removed `SslPin`, `PinValidator`, `SpkiExtractor`, `SslPinningMode`, and `onPinningFailure`

## 3.0.0

- Added SSL certificate pinning — pure Dart, zero native dependencies
- `obfuscationIssues` threat now conditionally included only on Android

## 2.0.1

- Refactored and improved test suite
- Improved documentation

## 2.0.0

- Added `secureHardwareNotAvailable` threat — detects devices without hardware-backed keystore (TEE/StrongBox on Android, Secure Enclave on iOS)
- Added `obfuscationIssues` threat — detects unobfuscated app binaries with readable class/symbol names (Android)
- Added `timeSpoofing` threat — detects disabled automatic time sync (Android)
- Added `locationSpoofing` threat — detects mock location apps and legacy mock location setting (Android)
- Added `multiInstance` threat — detects cloned/dual-app environments via user profile and cloner app scanning (Android)
- Updated `ThreatPolicy.medium` to include `obfuscationIssues`, `multiInstance`
- Updated `ThreatPolicy.high` to include `obfuscationIssues`, `multiInstance`, `secureHardwareNotAvailable`, `locationSpoofing`

## 1.1.1

- Renamed `isTrustedInstall()` → `isUntrustedInstall()` for semantic clarity
- Added `dispose()` method for resource cleanup
- Added `Threat.active` static set, eliminating repeated undefined filtering
- Fixed `RaspResult.hashCode` to be order-independent
- Fixed iOS `RepackagingDetector` treating TestFlight as App Store
- Fixed socket timeouts — 200ms on both platforms (was blocking up to 225s on iOS)
- Fixed Android `DevicePasscodeDetector` to fail-closed on exception
- Added `_ensureInitialized()` guard to screen capture methods
- Added thread safety: `NSLock` (iOS), `@Volatile` (Android) on shared state
- Extracted `AppEnvironment` singleton (iOS) to deduplicate dylib/receipt/provision checks
- Updated `ThreatPolicy` presets to include `trustedInstall` and `devicePasscode`
- Removed dead code: unused `validate()` methods, imports, redundant filtering

## 1.1.0

- **Breaking:** Renamed `tampered` → `repackaging` (`isTampered()` → `isRepackaged()`, `onTampered` → `onRepackaging`)
- Added `trustedInstall` threat — detects untrusted installation sources
- Improved iOS repackaging detection (injected dylibs, App Store fallback)
- All detectors now run on iOS simulator

## 1.0.1

- Added device passcode detection (Android & iOS)
- Restructured example app with MVVM architecture
- Added barrel files for cleaner imports

## 1.0.0

- Root/Jailbreak detection (Android & iOS)
- Emulator/Simulator detection (Android & iOS)
- Debugger detection (Android & iOS)
- Hook detection — Frida, Xposed, Cycript (Android & iOS)
- App integrity detection with signing certificate verification (Android & iOS)
- VPN connection detection (Android & iOS)
- Developer mode detection (Android)
- Screen capture protection (Android & iOS)
- Real-time threat monitoring with configurable intervals
- Individual on-demand threat checks
- Full security scan with `RaspResult`
- `ThreatPolicy` system with 4 preset levels and custom support
- Native enforcement — critical threats terminate the app before Dart code reacts
- `ThreatCallback` for per-threat callbacks
- `attachListener()` / `detachListener()` for runtime callback management
- `HashConverter` utility for SHA-256 hex ↔ Base64 conversion
