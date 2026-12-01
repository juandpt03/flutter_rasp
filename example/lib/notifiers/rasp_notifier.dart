import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';
import 'package:flutter_rasp_example/notifiers/monitor_notifier.dart';

class RaspState {
  const RaspState({
    this.detectedThreats = const {},
    this.scanResult = const RaspResult({}),
    this.hasScanResult = false,
  });

  final Set<Threat> detectedThreats;
  final RaspResult scanResult;
  final bool hasScanResult;

  bool get hasScanned => hasScanResult || detectedThreats.isNotEmpty;

  bool isDetected(Threat threat) =>
      detectedThreats.contains(threat) || (scanResult.threats[threat] ?? false);
}

class RaspNotifier extends ValueNotifier<RaspState> {
  RaspNotifier({required this.monitor, this.policy = ThreatPolicy.none})
    : super(const RaspState());

  final MonitorNotifier monitor;

  final ThreatPolicy policy;

  void updateThreats(Set<Threat> current) {
    value = RaspState(
      detectedThreats: current,
      scanResult: value.scanResult,
      hasScanResult: value.hasScanResult,
    );
    current.forEach(monitor.addThreat);
  }

  Future<void> runScan() async {
    monitor.addSystemMessage(AppStrings.runningScan);
    final result = await FlutterRasp.instance.scanAll();
    value = RaspState(scanResult: result, hasScanResult: true);
    monitor.addScanResults(result);
  }

  void clearThreats() {
    value = const RaspState();
    monitor.addSystemMessage(AppStrings.stateCleared);
  }
}
