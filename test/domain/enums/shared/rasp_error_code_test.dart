import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RaspErrorCode', () {
    test('every code carries a message', () {
      for (final code in RaspErrorCode.values) {
        expect(code.message, isNotEmpty, reason: code.name);
      }
    });

    test('fromNativeCode maps a known native code', () {
      expect(
        RaspErrorCode.fromNativeCode('MONITORING_ALREADY_ACTIVE'),
        RaspErrorCode.monitoringAlreadyActive,
      );
    });

    test('fromNativeCode falls back to unknown', () {
      expect(RaspErrorCode.fromNativeCode('NOT_A_CODE'), RaspErrorCode.unknown);
    });
  });
}
