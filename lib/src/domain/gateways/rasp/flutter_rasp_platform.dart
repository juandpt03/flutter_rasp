import 'package:flutter_rasp/src/domain/entities/entities.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class FlutterRaspPlatform extends PlatformInterface {
  FlutterRaspPlatform() : super(token: _token);

  static final Object _token = Object();

  static void verify(FlutterRaspPlatform platform) =>
      PlatformInterface.verifyToken(platform, _token);

  Future<void> startMonitoring(RaspConfig config);

  Future<void> stopMonitoring();

  Stream<List<String>> get threatStream;

  Future<bool> checkThreat(String threatName);

  Future<Map<String, bool>> scanAll(List<String> enabledThreats);

  Future<void> blockScreenCapture({required bool enabled});

  Future<bool> isScreenCaptureBlocked();

  Future<void> blockOverlays({required bool enabled});

  Future<void> initReporter(ReporterConfig config);

  Future<void> disposeReporter();

  Future<void> addBreadcrumb({
    required int timestampMs,
    required String category,
    required String level,
    required String message,
    required String dataJson,
  });

  Future<void> captureError({
    required String event,
    String? message,
    String? stackTrace,
    String? library,
  });

  Future<void> setReporterUserId(String? userId);

  Future<void> flushReporter();
}
