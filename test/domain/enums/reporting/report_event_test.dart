import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ReportEvent wire names match the native reporter events', () {
    expect(
      {for (final event in ReportEvent.values) event: event.wireName},
      {
        ReportEvent.manualCapture: 'manualCapture',
        ReportEvent.flutterError: 'flutterError',
        ReportEvent.dartError: 'dartError',
      },
    );
  });
}
