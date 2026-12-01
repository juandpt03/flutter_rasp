import 'package:flutter_rasp/src/app/app.dart';
import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_rasp/src/infrastructure/infrastructure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes/fake_flutter_rasp_platform.dart';
import '../../support/fakes/unverified_flutter_rasp_platform.dart';

void main() {
  group('RaspDependency', () {
    test('wires the Pigeon implementation by default', () {
      expect(RaspDependency.platform, isA<PigeonFlutterRasp>());
    });

    test('replaces the platform with a verified implementation', () {
      final previous = RaspDependency.platform;
      addTearDown(() => RaspDependency.platform = previous);
      final fake = FakeFlutterRaspPlatform();
      addTearDown(fake.controller.close);

      RaspDependency.platform = fake;

      expect(RaspDependency.platform, same(fake));
    });

    test('rejects an implementation that skips the platform token', () {
      final previous = RaspDependency.platform;
      addTearDown(() => RaspDependency.platform = previous);
      final FlutterRaspPlatform unverified = UnverifiedFlutterRaspPlatform();

      expect(
        () => RaspDependency.platform = unverified,
        throwsA(isA<AssertionError>()),
      );
      expect(RaspDependency.platform, same(previous));
    });
  });
}
