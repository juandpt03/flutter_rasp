/// Security threats that flutter_rasp can detect.
enum Threat {
  /// Root (Android) or jailbreak (iOS).
  root,

  /// Running on an emulator or simulator.
  emulator,

  /// Attached debugger (JDWP, ptrace).
  debug,

  /// Frida, Xposed, Cycript, Substrate.
  hook,

  /// App signature or bundle has been modified.
  repackaging,

  /// Installed from a source outside the trusted list
  /// (`AndroidRaspConfig.supportedStores`) on Android, or a cracked copy of
  /// an App Store or TestFlight build on iOS. Development, ad hoc and
  /// enterprise builds are covered by [repackaging] instead.
  ///
  /// Note: on Android some install channels don't always expose the installer
  /// package name to the OS (e.g. sideload or Firebase App Distribution), so
  /// this check may not flag them. For robust app-integrity validation on
  /// Android, it's recommended to pair it with [repackaging] and
  /// `AndroidRaspConfig.signingCertHashes`.
  trustedInstall,

  /// Active VPN connection.
  vpn,

  /// Android only: developer options enabled.
  developerMode,

  /// Android only: ADB (Android Debug Bridge) is enabled.
  adbEnabled,

  /// No screen lock configured.
  devicePasscode,

  /// Device lacks hardware-backed keystore (TEE/StrongBox/Secure Enclave).
  secureHardwareNotAvailable,

  /// App binary is not obfuscated — class/symbol names are readable.
  obfuscationIssues,

  /// Android only: system clock may be spoofed (auto-time disabled).
  timeSpoofing,

  /// Mock locations enabled or a mock-location app installed (Android), or
  /// the last known location simulated by software (iOS 15+, only when the
  /// app already uses location and has permission).
  locationSpoofing,

  /// Android only: app running in a cloned/dual-app environment.
  multiInstance,

  /// The app is running with data that belongs to a different device
  /// (backup restore, device transfer, or data cloning).
  ///
  /// Recommended response is re-enrollment (invalidate the session and
  /// require a fresh login) rather than terminating the app: migrating to
  /// a new phone is a legitimate user flow.
  ///
  /// On Android this works with the app's default backup configuration;
  /// apps that customize it (`android:allowBackup="false"` or restrictive
  /// `dataExtractionRules`) may not report this threat.
  deviceBinding,

  /// The screen is being recorded, mirrored or captured (iOS, and
  /// Android 15+). Pair it with `FlutterRasp.blockScreenCapture` to hide
  /// sensitive content while it happens.
  screenRecording,

  /// Android only: an accessibility service is enabled from an app that is
  /// neither part of the system nor installed from a trusted store. Banking
  /// malware abuses accessibility to read the screen and act for the user.
  untrustedAccessibility,

  undefined;

  static final Set<Threat> active = Set.unmodifiable(
    values.where((threat) => threat != undefined).toSet(),
  );

  static Threat fromName(String name) {
    return Threat.values.firstWhere(
      (threat) => threat.name == name,
      orElse: () => Threat.undefined,
    );
  }
}
