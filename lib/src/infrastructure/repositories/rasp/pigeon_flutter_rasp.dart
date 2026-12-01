import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_rasp/src/infrastructure/datasources/datasources.dart';

final class PigeonFlutterRasp extends FlutterRaspPlatform
    implements FlutterRaspFlutterApi {
  static const _timeout = Duration(seconds: 30);

  final FlutterRaspHostApi _hostApi = FlutterRaspHostApi();
  final StreamController<List<String>> _threatController =
      StreamController<List<String>>.broadcast();
  bool _flutterApiSetUp = false;

  @override
  Future<void> startMonitoring(RaspConfig config) async {
    _ensureFlutterApiSetUp();
    final message = _configMessage(config);
    await _call(() => _hostApi.startMonitoring(message));
  }

  @override
  Future<void> stopMonitoring() => _call(_hostApi.stopMonitoring);

  @override
  Stream<List<String>> get threatStream => _threatController.stream;

  @override
  Future<bool> checkThreat(String threatName) =>
      _call(() => _hostApi.checkThreat(threatName));

  @override
  Future<Map<String, bool>> scanAll(List<String> enabledThreats) async {
    final result = await _call(() => _hostApi.scanAll(enabledThreats));
    return {
      for (final entry in result.results) entry.threatName: entry.detected,
    };
  }

  @override
  Future<void> blockScreenCapture({required bool enabled}) =>
      _call(() => _hostApi.blockScreenCapture(enabled));

  @override
  Future<bool> isScreenCaptureBlocked() =>
      _call(_hostApi.isScreenCaptureBlocked);

  @override
  Future<void> blockOverlays({required bool enabled}) =>
      _call(() => _hostApi.blockOverlays(enabled));

  @override
  Future<void> initReporter(ReporterConfig config) async {
    _ensureFlutterApiSetUp();
    final message = ReporterConfigMessage(
      endpoint: config.endpoint.toString(),
      headers: config.headers,
      hmacKey: config.hmacKey,
      pinnedCertPem: config.pinnedCertPem,
      exitTimeoutMs: config.exitTimeout.inMilliseconds,
      httpTimeoutMs: config.httpTimeout.inMilliseconds,
      maxBreadcrumbs: config.maxBreadcrumbs,
      maxPendingReports: config.maxPendingReports,
      retryBackoffsMs: config.retryBackoffs
          .map((backoff) => backoff.inMilliseconds)
          .toList(),
      captureFlutterErrors: config.captureFlutterErrors,
      capturePlatformErrors: config.capturePlatformErrors,
      captureExitThreats: config.captureExitThreats,
      captureDetectedThreats: config.captureDetectedThreats,
      userId: config.userId,
    );
    await _call(() => _hostApi.initReporter(message));
  }

  @override
  Future<void> disposeReporter() => _call(_hostApi.disposeReporter);

  @override
  Future<void> addBreadcrumb({
    required int timestampMs,
    required String category,
    required String level,
    required String message,
    required String dataJson,
  }) => _call(
    () => _hostApi.addBreadcrumb(
      BreadcrumbMessage(
        timestampMs: timestampMs,
        category: category,
        level: level,
        message: message,
        dataJson: dataJson,
      ),
    ),
  );

  @override
  Future<void> captureError({
    required String event,
    String? message,
    String? stackTrace,
    String? library,
  }) => _call(
    () => _hostApi.captureError(
      CaptureErrorMessage(
        event: event,
        message: message,
        stackTrace: stackTrace,
        library: library,
      ),
    ),
  );

  @override
  Future<void> setReporterUserId(String? userId) =>
      _call(() => _hostApi.setReporterUserId(userId));

  @override
  Future<void> flushReporter() => _call(_hostApi.flushReporter);

  @override
  Future<void> onThreatsDetected(List<String> threats) async {
    _threatController.add(threats);
  }

  void _ensureFlutterApiSetUp() {
    if (_flutterApiSetUp) return;
    FlutterRaspFlutterApi.setUp(this);
    _flutterApiSetUp = true;
  }

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on PlatformException catch (error) {
      throw RaspException.fromPlatform(error);
    } on TimeoutException {
      throw RaspException.timeout();
    }
  }

  static RaspConfigMessage _configMessage(RaspConfig config) {
    final map = config.toMap();
    return RaspConfigMessage(
      enabledThreats: _strings(map[RaspConfigKeys.enabledThreats]),
      exitThreats: _strings(map[RaspConfigKeys.exitThreats]),
      monitoringIntervalMs: map[RaspConfigKeys.monitoringInterval] as int,
      androidConfig: _androidMessage(map[RaspConfigKeys.androidConfig]),
      iosConfig: _iosMessage(map[RaspConfigKeys.iosConfig]),
    );
  }

  static AndroidConfigMessage? _androidMessage(Object? config) =>
      switch (config) {
        {
          RaspConfigKeys.signingCertHashes: final List<Object?> hashes,
          RaspConfigKeys.supportedStores: final List<Object?> stores,
        } =>
          AndroidConfigMessage(
            signingCertHashes: hashes.cast<String>(),
            supportedStores: stores.cast<String>(),
          ),
        _ => null,
      };

  static IosConfigMessage? _iosMessage(Object? config) => switch (config) {
    {
      RaspConfigKeys.teamId: final String teamId,
      RaspConfigKeys.bundleIds: final List<Object?> bundleIds,
    } =>
      IosConfigMessage(teamId: teamId, bundleIds: bundleIds.cast<String>()),
    _ => null,
  };

  static List<String> _strings(Object? value) => switch (value) {
    final List<Object?> values => values.cast<String>(),
    _ => const [],
  };
}
