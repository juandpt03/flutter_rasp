import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes/failing_flutter_rasp_platform.dart';
import '../support/fakes/fake_flutter_rasp_platform.dart';
import '../support/fresh_rasp.dart';
import '../support/platform_override.dart';

void main() {
  group('FlutterRasp.initialize(reporter:)', () {
    late FakeFlutterRaspPlatform fakePlatform;
    late FlutterRasp rasp;

    setUp(() async {
      fakePlatform = FakeFlutterRaspPlatform();
      usePlatform(fakePlatform);
      addTearDown(fakePlatform.controller.close);
      // Runs before the platform is restored (tear-downs run in reverse).
      addTearDown(RaspReporter.instance.dispose);
      rasp = freshRasp();
      await RaspReporter.instance.resetForTesting();
    });

    test('boots the reporter when a config is provided', () async {
      final cfg = ReporterConfig(endpoint: Uri.parse('https://example.com'));

      await rasp.initialize(onThreatDetected: (_) {}, reporter: cfg);

      expect(RaspReporter.instance.isInitialized, isTrue);
      expect(fakePlatform.initReporterCalls, 1);
      expect(fakePlatform.lastReporterConfig, cfg);
    });

    test('leaves the reporter alone when no config is provided', () async {
      await rasp.initialize(onThreatDetected: (_) {});
      expect(RaspReporter.instance.isInitialized, isFalse);
      expect(fakePlatform.initReporterCalls, 0);
    });

    test('rolls the reporter back if RASP setup fails', () async {
      // Swap to a platform that throws on startMonitoring.
      final failingPlatform = FailingFlutterRaspPlatform();
      addTearDown(failingPlatform.controller.close);
      usePlatform(failingPlatform);
      rasp = freshRasp();

      await expectLater(
        rasp.initialize(
          onThreatDetected: (_) {},
          reporter: ReporterConfig(endpoint: Uri.parse('https://x')),
        ),
        throwsA(isA<RaspException>()),
      );

      expect(RaspReporter.instance.isInitialized, isFalse);
      expect(rasp.isInitialized, isFalse);
    });

    test('dispose tears down the reporter it started', () async {
      final cfg = ReporterConfig(endpoint: Uri.parse('https://example.com'));
      await rasp.initialize(onThreatDetected: (_) {}, reporter: cfg);

      await rasp.dispose();

      expect(RaspReporter.instance.isInitialized, isFalse);
      expect(fakePlatform.disposeReporterCalls, 1);
    });

    test('can be re-initialized with a reporter after dispose', () async {
      final cfg = ReporterConfig(endpoint: Uri.parse('https://example.com'));
      await rasp.initialize(onThreatDetected: (_) {}, reporter: cfg);
      await rasp.dispose();

      await rasp.initialize(onThreatDetected: (_) {}, reporter: cfg);

      expect(rasp.isInitialized, isTrue);
      expect(RaspReporter.instance.isInitialized, isTrue);
      expect(fakePlatform.initReporterCalls, 2);
    });

    test('dispose keeps a reporter it did not start', () async {
      final cfg = ReporterConfig(endpoint: Uri.parse('https://example.com'));
      await RaspReporter.instance.initialize(cfg);
      await rasp.initialize(onThreatDetected: (_) {});

      await rasp.dispose();

      expect(RaspReporter.instance.isInitialized, isTrue);
      expect(fakePlatform.disposeReporterCalls, 0);
    });

    test('dispose keeps a reporter re-initialized by the app', () async {
      await rasp.initialize(
        onThreatDetected: (_) {},
        reporter: ReporterConfig(endpoint: Uri.parse('https://a.example.com')),
      );
      await RaspReporter.instance.dispose();
      final appCfg = ReporterConfig(
        endpoint: Uri.parse('https://b.example.com'),
      );
      await RaspReporter.instance.initialize(appCfg);

      await rasp.dispose();

      expect(RaspReporter.instance.config, same(appCfg));
    });
  });
}
