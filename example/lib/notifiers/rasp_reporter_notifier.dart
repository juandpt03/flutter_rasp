import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';
import 'package:flutter_rasp_example/notifiers/monitor_notifier.dart';

class RaspReporterState {
  const RaspReporterState({this.lastReportSummary = ''});

  final String lastReportSummary;
}

class RaspReporterNotifier extends ValueNotifier<RaspReporterState> {
  RaspReporterNotifier({required this.monitor})
    : super(const RaspReporterState());

  final MonitorNotifier monitor;

  Future<void> forceDartError() async {
    monitor.addSystemMessage(AppStrings.forcingDartError);
    await RaspReporter.instance.captureException(
      StateError(AppStrings.simulatedCrash),
      stackTrace: StackTrace.current,
      hint: ExampleConfig.manualErrorHint,
    );
    _updateSummary(AppStrings.manualErrorSent);
  }

  Future<void> flushNow() async {
    monitor.addSystemMessage(AppStrings.flushingReports);
    await RaspReporter.instance.flushPending();
    _updateSummary(AppStrings.flushRequested);
  }

  void _updateSummary(String message) {
    value = RaspReporterState(lastReportSummary: message);
  }
}
