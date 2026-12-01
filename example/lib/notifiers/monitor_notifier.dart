import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';
import 'package:flutter_rasp_example/models/models.dart';

class MonitorNotifier extends ValueNotifier<List<MonitorLog>> {
  MonitorNotifier() : super(const []);

  static const _maxEntries = 200;

  void addThreat(Threat threat) => _append(MonitorLog.fromMonitor(threat));

  void addScanResults(RaspResult result) {
    if (result.threats.isEmpty) {
      _append(MonitorLog.system(AppStrings.scanWithoutThreats));
      return;
    }

    for (final entry in result.threats.entries) {
      _append(
        entry.value
            ? MonitorLog.fromScan(entry.key)
            : MonitorLog.safeScan(entry.key),
      );
    }
  }

  void addSystemMessage(String message) => _append(MonitorLog.system(message));

  void clear() {
    value = const [];
  }

  void _append(MonitorLog entry) {
    final updated = [...value, entry];
    value = updated.length > _maxEntries
        ? updated.sublist(updated.length - _maxEntries)
        : updated;
  }
}
