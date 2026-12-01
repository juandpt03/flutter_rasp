/// Per-threat callbacks invoked by `FlutterRasp` when threats are detected.
///
/// Pass to `FlutterRasp.initialize` or `FlutterRasp.attachListener`:
///
/// ```dart
/// ThreatCallback(
///   onRoot: () => debugPrint('Rooted!'),
///   onVpn: () => debugPrint('VPN active!'),
/// );
/// ```
class ThreatCallback {
  const ThreatCallback({
    this.onRoot,
    this.onEmulator,
    this.onDebug,
    this.onHook,
    this.onRepackaging,
    this.onTrustedInstall,
    this.onVpn,
    this.onDeveloperMode,
    this.onAdbEnabled,
    this.onDevicePasscode,
    this.onSecureHardwareNotAvailable,
    this.onObfuscationIssues,
    this.onTimeSpoofing,
    this.onLocationSpoofing,
    this.onMultiInstance,
    this.onDeviceBinding,
    this.onScreenRecording,
    this.onUntrustedAccessibility,
  });

  final void Function()? onRoot;
  final void Function()? onEmulator;
  final void Function()? onDebug;
  final void Function()? onHook;
  final void Function()? onRepackaging;
  final void Function()? onTrustedInstall;
  final void Function()? onVpn;
  final void Function()? onDeveloperMode;
  final void Function()? onAdbEnabled;
  final void Function()? onDevicePasscode;
  final void Function()? onSecureHardwareNotAvailable;
  final void Function()? onObfuscationIssues;
  final void Function()? onTimeSpoofing;
  final void Function()? onLocationSpoofing;
  final void Function()? onMultiInstance;
  final void Function()? onDeviceBinding;
  final void Function()? onScreenRecording;
  final void Function()? onUntrustedAccessibility;
}
