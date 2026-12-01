import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/src/app/di/di.dart';
import 'package:flutter_rasp/src/app/rasp_reporter.dart';
import 'package:flutter_rasp/src/domain/domain.dart';

/// Main entry point for the flutter_rasp plugin.
///
/// Provides real-time threat monitoring, on-demand security scans,
/// and screen capture protection for Android and iOS.
class FlutterRasp {
  FlutterRasp._();

  static final FlutterRasp instance = FlutterRasp._();

  static const _breadcrumbCategory = 'rasp';
  static const _threatsDetectedMessage = 'threats detected';
  static const _scanAllMessage = 'scanAll';
  static const _checkThreatMessage = 'checkThreat';
  static const _threatsKey = 'threats';
  static const _requestedKey = 'requested';
  static const _threatKey = 'threat';

  FlutterRaspPlatform get _platform => RaspDependency.platform;

  StreamSubscription<List<String>>? _subscription;
  ReporterConfig? _ownedReporter;
  ThreatCallback _threatCallback = const ThreatCallback();
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Starts real-time threat monitoring. Provide at least one of
  /// [onThreatDetected] or [threatCallback]. Pass [reporter] to also
  /// boot the [RaspReporter] in the same call.
  Future<void> initialize({
    RaspConfig config = RaspConfig.defaultConfig,
    void Function(Set<Threat> threats)? onThreatDetected,
    ThreatCallback? threatCallback,
    ReporterConfig? reporter,
  }) async {
    if (_initialized) {
      throw RaspException.alreadyInitialized();
    }
    if (onThreatDetected == null && threatCallback == null) {
      throw RaspException.invalidArgument();
    }
    if (reporter != null) {
      await RaspReporter.instance.initialize(reporter);
      _ownedReporter = reporter;
    }
    try {
      config.validate();
      _warnIfRepackagingUnconfigured(config);
      _initialized = true;
      _threatCallback = threatCallback ?? const ThreatCallback();
      _subscription = _platform.threatStream.listen(
        (threatNames) => _onThreatNames(threatNames, onThreatDetected),
        onError: (Object error) {
          debugPrint('FlutterRasp stream error: $error');
        },
        onDone: _clearMonitoringState,
      );
      await _platform.startMonitoring(config);
    } on Object catch (_) {
      final subscription = _subscription;
      _clearMonitoringState();
      try {
        await subscription?.cancel();
      } on Object catch (_) {}
      try {
        await _platform.stopMonitoring();
      } on Object catch (_) {}
      if (reporter != null && RaspReporter.instance.isInitialized) {
        try {
          await RaspReporter.instance.dispose();
        } on Object catch (_) {}
      }
      _ownedReporter = null;
      rethrow;
    }
  }

  /// Replaces the current [ThreatCallback] at runtime.
  ///
  /// Throws [RaspException] if not initialized.
  void attachListener(ThreatCallback callback) {
    _ensureInitialized();
    _threatCallback = callback;
  }

  void detachListener() {
    _threatCallback = const ThreatCallback();
  }

  /// Runs a one-time scan. If [enabledThreats] is empty, all threats are
  /// scanned.
  Future<RaspResult> scanAll({Set<Threat> enabledThreats = const {}}) async {
    _ensureInitialized();
    final threats = enabledThreats.isEmpty
        ? Threat.active
        : enabledThreats.intersection(Threat.active);
    final names = threats.map((threat) => threat.name).toList();
    _breadcrumb(_scanAllMessage, data: {_requestedKey: names});
    final result = await _platform.scanAll(names);
    return RaspResult.fromMap(result);
  }

  Future<bool> isRooted() => _check(Threat.root);

  Future<bool> isEmulator() => _check(Threat.emulator);

  Future<bool> isDebugged() => _check(Threat.debug);

  Future<bool> isHooked() => _check(Threat.hook);

  Future<bool> isRepackaged() => _check(Threat.repackaging);

  Future<bool> isUntrustedInstall() => _check(Threat.trustedInstall);

  Future<bool> isVpnConnected() => _check(Threat.vpn);

  Future<bool> isDeveloperMode() => _check(Threat.developerMode);

  Future<bool> isAdbEnabled() => _check(Threat.adbEnabled);

  Future<bool> isDevicePasscodeDisabled() => _check(Threat.devicePasscode);

  Future<bool> isSecureHardwareUnavailable() =>
      _check(Threat.secureHardwareNotAvailable);

  Future<bool> hasObfuscationIssues() => _check(Threat.obfuscationIssues);

  Future<bool> isTimeSpoofed() => _check(Threat.timeSpoofing);

  Future<bool> isLocationSpoofed() => _check(Threat.locationSpoofing);

  Future<bool> isMultiInstance() => _check(Threat.multiInstance);

  Future<bool> isDeviceBindingCompromised() => _check(Threat.deviceBinding);

  Future<bool> isScreenRecorded() => _check(Threat.screenRecording);

  Future<bool> hasUntrustedAccessibility() =>
      _check(Threat.untrustedAccessibility);

  /// When `true`, hides app content from screenshots and screen recordings.
  Future<void> blockScreenCapture(bool enabled) {
    _ensureInitialized();
    return _platform.blockScreenCapture(enabled: enabled);
  }

  Future<bool> isScreenCaptureBlocked() {
    _ensureInitialized();
    return _platform.isScreenCaptureBlocked();
  }

  /// When `true`, hides other apps' windows drawn over this app (overlay
  /// and tapjacking attacks) while it is in the foreground. Android 12+;
  /// no effect on older Android versions or iOS.
  Future<void> blockOverlays(bool enabled) {
    _ensureInitialized();
    return _platform.blockOverlays(enabled: enabled);
  }

  /// Stops monitoring and releases all resources, including the
  /// reporter started by [initialize].
  Future<void> dispose() async {
    final ownedReporter = _ownedReporter;
    _release();
    try {
      await _platform.stopMonitoring();
    } finally {
      if (ownedReporter != null &&
          identical(RaspReporter.instance.config, ownedReporter)) {
        await RaspReporter.instance.dispose();
      }
    }
  }

  @visibleForTesting
  void resetForTesting() => _release();

  void _release() {
    unawaited(_subscription?.cancel());
    _clearMonitoringState();
    _ownedReporter = null;
  }

  void _clearMonitoringState() {
    _subscription = null;
    _initialized = false;
    _threatCallback = const ThreatCallback();
  }

  void _onThreatNames(
    List<String> threatNames,
    void Function(Set<Threat> threats)? onThreatDetected,
  ) {
    final threats = threatNames
        .map(Threat.fromName)
        .where((threat) => threat != Threat.undefined)
        .toSet();
    if (threats.isEmpty) return;
    _breadcrumb(
      _threatsDetectedMessage,
      level: BreadcrumbLevel.warning,
      data: {_threatsKey: threats.map((threat) => threat.name).toList()},
    );
    onThreatDetected?.call(threats);
    final callback = _threatCallback;
    for (final threat in threats) {
      _dispatch(threat, callback);
    }
  }

  void _warnIfRepackagingUnconfigured(RaspConfig config) {
    if (!kDebugMode || HostPlatform.current != HostPlatform.android) {
      return;
    }
    final monitored =
        config.enabledThreats.isEmpty ||
        config.enabledThreats.contains(Threat.repackaging) ||
        config.policy.exitThreats.contains(Threat.repackaging);
    if (monitored && config.androidConfig == null) {
      debugPrint(
        'flutter_rasp: repackaging detection is inactive on Android because '
        'RaspConfig.androidConfig is not set. Provide '
        'AndroidRaspConfig(signingCertHashes: [...]) to enable it.',
      );
    }
  }

  void _ensureInitialized() {
    if (!_initialized) throw RaspException.notInitialized();
  }

  Future<bool> _check(Threat threat) {
    _ensureInitialized();
    _breadcrumb(_checkThreatMessage, data: {_threatKey: threat.name});
    return _platform.checkThreat(threat.name);
  }

  void _breadcrumb(
    String message, {
    BreadcrumbLevel level = BreadcrumbLevel.info,
    Map<String, Object?> data = const <String, Object?>{},
  }) {
    if (!RaspReporter.instance.isInitialized) return;
    unawaited(
      RaspReporter.instance.addBreadcrumb(
        message: message,
        category: _breadcrumbCategory,
        level: level,
        data: data,
      ),
    );
  }

  void _dispatch(Threat threat, ThreatCallback callback) {
    final handler = switch (threat) {
      Threat.root => callback.onRoot,
      Threat.emulator => callback.onEmulator,
      Threat.debug => callback.onDebug,
      Threat.hook => callback.onHook,
      Threat.repackaging => callback.onRepackaging,
      Threat.trustedInstall => callback.onTrustedInstall,
      Threat.vpn => callback.onVpn,
      Threat.developerMode => callback.onDeveloperMode,
      Threat.adbEnabled => callback.onAdbEnabled,
      Threat.devicePasscode => callback.onDevicePasscode,
      Threat.secureHardwareNotAvailable =>
        callback.onSecureHardwareNotAvailable,
      Threat.obfuscationIssues => callback.onObfuscationIssues,
      Threat.timeSpoofing => callback.onTimeSpoofing,
      Threat.locationSpoofing => callback.onLocationSpoofing,
      Threat.multiInstance => callback.onMultiInstance,
      Threat.deviceBinding => callback.onDeviceBinding,
      Threat.screenRecording => callback.onScreenRecording,
      Threat.untrustedAccessibility => callback.onUntrustedAccessibility,
      Threat.undefined => null,
    };
    handler?.call();
  }
}
