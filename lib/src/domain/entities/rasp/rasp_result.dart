import 'package:flutter_rasp/src/domain/enums/enums.dart';

/// Result of a full security scan from `FlutterRasp.scanAll`.
class RaspResult {
  const RaspResult(this.threats);

  factory RaspResult.fromMap(Map<String, bool> map) {
    final threats = <Threat, bool>{};
    for (final entry in map.entries) {
      final threat = Threat.fromName(entry.key);
      if (threat != Threat.undefined) threats[threat] = entry.value;
    }
    return RaspResult(threats);
  }

  final Map<Threat, bool> threats;

  bool get isCompromised => threats.values.any((detected) => detected);

  Set<Threat> get detectedThreats => threats.entries
      .where((entry) => entry.value)
      .map((entry) => entry.key)
      .toSet();

  bool get isRooted => threats[Threat.root] ?? false;

  bool get isEmulator => threats[Threat.emulator] ?? false;

  bool get isDebugged => threats[Threat.debug] ?? false;

  bool get isHooked => threats[Threat.hook] ?? false;

  bool get isRepackaged => threats[Threat.repackaging] ?? false;

  bool get isUntrustedInstall => threats[Threat.trustedInstall] ?? false;

  bool get isVpnConnected => threats[Threat.vpn] ?? false;

  bool get isDeveloperMode => threats[Threat.developerMode] ?? false;

  bool get isAdbEnabled => threats[Threat.adbEnabled] ?? false;

  bool get isDevicePasscodeDisabled => threats[Threat.devicePasscode] ?? false;

  bool get isSecureHardwareUnavailable =>
      threats[Threat.secureHardwareNotAvailable] ?? false;

  bool get hasObfuscationIssues => threats[Threat.obfuscationIssues] ?? false;

  bool get isTimeSpoofed => threats[Threat.timeSpoofing] ?? false;

  bool get isLocationSpoofed => threats[Threat.locationSpoofing] ?? false;

  bool get isMultiInstance => threats[Threat.multiInstance] ?? false;

  bool get isDeviceBindingCompromised => threats[Threat.deviceBinding] ?? false;

  bool get isScreenRecorded => threats[Threat.screenRecording] ?? false;

  bool get hasUntrustedAccessibility =>
      threats[Threat.untrustedAccessibility] ?? false;

  @override
  String toString() => 'RaspResult(detected: $detectedThreats)';

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes, annotating it would change the public API
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RaspResult &&
          runtimeType == other.runtimeType &&
          _mapsEqual(threats, other.threats);

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes, annotating it would change the public API
  int get hashCode => Object.hashAllUnordered(
    threats.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );

  static bool _mapsEqual(Map<Threat, bool> a, Map<Threat, bool> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
