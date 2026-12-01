import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_flutter_rasp_platform.dart';
import '../../../support/fakes/unverified_flutter_rasp_platform.dart';

void main() {
  group('FlutterRaspPlatform', () {
    test('verify accepts a mock platform', () {
      final fake = FakeFlutterRaspPlatform();
      addTearDown(fake.controller.close);

      expect(() => FlutterRaspPlatform.verify(fake), returnsNormally);
    });

    test('verify rejects a platform that only implements the contract', () {
      expect(
        () => FlutterRaspPlatform.verify(UnverifiedFlutterRaspPlatform()),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
