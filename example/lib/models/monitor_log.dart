import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';

class MonitorLog {
  const MonitorLog._({
    required this.timestamp,
    required this.source,
    this.threat = Threat.undefined,
    this.message = '',
  });

  factory MonitorLog.fromMonitor(Threat threat) => MonitorLog._(
    threat: threat,
    timestamp: DateTime.now(),
    source: LogSource.monitor,
  );

  factory MonitorLog.fromScan(Threat threat) => MonitorLog._(
    threat: threat,
    timestamp: DateTime.now(),
    source: LogSource.scan,
  );

  factory MonitorLog.safeScan(Threat threat) => MonitorLog._(
    threat: threat,
    timestamp: DateTime.now(),
    source: LogSource.safeScan,
  );

  factory MonitorLog.system(String message) => MonitorLog._(
    message: message,
    timestamp: DateTime.now(),
    source: LogSource.system,
  );

  static const _twoDigits = 2;
  static const _threeDigits = 3;
  static const _padding = '0';

  final Threat threat;
  final String message;
  final DateTime timestamp;
  final LogSource source;

  String get timeFormatted {
    final hour = _padded(timestamp.hour, _twoDigits);
    final minute = _padded(timestamp.minute, _twoDigits);
    final second = _padded(timestamp.second, _twoDigits);
    final millisecond = _padded(timestamp.millisecond, _threeDigits);
    return '$hour:$minute:$second.$millisecond';
  }

  String get label => source == LogSource.system ? message : threat.logLabel;

  String get sourceTag => source.tag;

  static String _padded(int value, int width) =>
      value.toString().padLeft(width, _padding);
}

enum LogSource {
  monitor(AppStrings.monitorTag),
  scan(AppStrings.scanTag),
  safeScan(AppStrings.safeTag),
  system(AppStrings.systemTag);

  const LogSource(this.tag);

  final String tag;
}
