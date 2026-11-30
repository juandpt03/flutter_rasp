import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes/fake_flutter_rasp_platform.dart';
import '../support/platform_override.dart';

void main() {
  late FakeFlutterRaspPlatform fakePlatform;
  late RaspReporter reporter;

  setUp(() async {
    fakePlatform = FakeFlutterRaspPlatform();
    usePlatform(fakePlatform);
    addTearDown(fakePlatform.controller.close);
    // Runs before the platform is restored (tear-downs run in reverse).
    addTearDown(RaspReporter.instance.dispose);
    reporter = RaspReporter.instance;
    await reporter.resetForTesting();
  });

  // Error capture is opt-in (off by default), so enable it explicitly
  // here — these tests exercise the installed-handler behavior.
  ReporterConfig configFor() => ReporterConfig(
    endpoint: Uri.parse('https://example.com/v1/ingest'),
    headers: const {'X-Project-Id': 'test'},
    captureFlutterErrors: true,
    capturePlatformErrors: true,
  );

  group('initialize', () {
    test('forwards config across the bridge', () async {
      final cfg = configFor();
      await reporter.initialize(cfg);

      expect(reporter.isInitialized, isTrue);
      expect(reporter.config, cfg);
      expect(fakePlatform.initReporterCalls, 1);
      expect(fakePlatform.lastReporterConfig, cfg);
    });

    test('throws when called twice without dispose', () async {
      await reporter.initialize(configFor());

      expect(
        () => reporter.initialize(configFor()),
        throwsA(
          isA<RaspException>().having(
            (e) => e.errorCode,
            'errorCode',
            RaspErrorCode.raspReporterAlreadyInitialized,
          ),
        ),
      );
      expect(fakePlatform.initReporterCalls, 1);
    });

    test(
      'captureFlutterErrors:false leaves FlutterError.onError untouched',
      () async {
        final original = FlutterError.onError;
        addTearDown(() => FlutterError.onError = original);

        await reporter.initialize(
          ReporterConfig(
            endpoint: Uri.parse('https://example.com'),
            captureFlutterErrors: false,
          ),
        );

        expect(identical(FlutterError.onError, original), isTrue);
      },
    );

    test('captureFlutterErrors:true installs a chained handler', () async {
      final original = FlutterError.onError;
      addTearDown(() => FlutterError.onError = original);

      await reporter.initialize(configFor());

      expect(identical(FlutterError.onError, original), isFalse);
      expect(FlutterError.onError, isNotNull);
    });
  });

  group('dispose', () {
    test('tears native down and restores handlers', () async {
      final original = FlutterError.onError;
      addTearDown(() => FlutterError.onError = original);

      await reporter.initialize(configFor());
      await reporter.dispose();

      expect(reporter.isInitialized, isFalse);
      expect(fakePlatform.disposeReporterCalls, 1);
      expect(identical(FlutterError.onError, original), isTrue);
    });

    test('is a no-op when not initialized', () async {
      await reporter.dispose();
      expect(fakePlatform.disposeReporterCalls, 0);
    });
  });

  group('addBreadcrumb', () {
    test('forwards every field and encodes data as JSON', () async {
      await reporter.initialize(configFor());

      await reporter.addBreadcrumb(
        message: 'user tapped login',
        category: 'ui',
        level: BreadcrumbLevel.warning,
        data: const {'screen': 'home', 'attempt': 2},
      );

      expect(fakePlatform.breadcrumbs, hasLength(1));
      final b = fakePlatform.breadcrumbs.single;
      expect(b['message'], 'user tapped login');
      expect(b['category'], 'ui');
      expect(b['level'], 'warning');
      expect(b['timestampMs'], isA<int>());
      expect(jsonDecode(b['dataJson']! as String), {
        'screen': 'home',
        'attempt': 2,
      });
    });

    test('skips the dataJson serialization when data is empty', () async {
      await reporter.initialize(configFor());
      await reporter.addBreadcrumb(message: 'no data');

      expect(fakePlatform.breadcrumbs.single['dataJson'], '');
    });

    test('is a no-op before initialize()', () async {
      await reporter.addBreadcrumb(message: 'ignored');
      expect(fakePlatform.breadcrumbs, isEmpty);
    });
  });

  group('captureException', () {
    test('ships type=manual with message + stack', () async {
      await reporter.initialize(configFor());

      final stack = StackTrace.current;
      await reporter.captureException(StateError('boom'), stackTrace: stack);

      expect(fakePlatform.capturedErrors, hasLength(1));
      final e = fakePlatform.capturedErrors.single;
      expect(e['event'], 'manualCapture');
      expect(e['message'], contains('Bad state: boom'));
      expect(e['stackTrace'], stack.toString());
    });

    test('prefers `hint` over the exception toString', () async {
      await reporter.initialize(configFor());
      await reporter.captureException(
        Exception('low-level'),
        hint: 'user pressed Force error',
      );

      expect(
        fakePlatform.capturedErrors.single['message'],
        'user pressed Force error',
      );
    });

    test('is a no-op before initialize()', () async {
      await reporter.captureException(Exception('x'));
      expect(fakePlatform.capturedErrors, isEmpty);
    });
  });

  group('setUserId / flushPending', () {
    test('setUserId reaches the platform', () async {
      await reporter.initialize(configFor());
      await reporter.setUserId('u-1');
      expect(fakePlatform.lastUserId, 'u-1');
    });

    test('setUserId is a no-op before initialize()', () async {
      await reporter.setUserId('u-1');
      expect(fakePlatform.lastUserId, isNull);
    });

    test('flushPending reaches the platform', () async {
      await reporter.initialize(configFor());
      await reporter.flushPending();
      expect(fakePlatform.flushCalls, 1);
    });

    test('flushPending is a no-op before initialize()', () async {
      await reporter.flushPending();
      expect(fakePlatform.flushCalls, 0);
    });
  });

  group('Dart-side error capture', () {
    test('hooked FlutterError.onError ships a flutterError report', () async {
      final original = FlutterError.onError;
      addTearDown(() => FlutterError.onError = original);

      await reporter.initialize(configFor());

      FlutterError.onError!(
        FlutterErrorDetails(
          exception: StateError('flutter-fail'),
          library: 'rendering',
        ),
      );

      await Future<void>.delayed(Duration.zero);

      expect(fakePlatform.capturedErrors, hasLength(1));
      final e = fakePlatform.capturedErrors.single;
      expect(e['event'], 'flutterError');
      expect(e['library'], 'rendering');
      expect(e['message'], contains('flutter-fail'));
    });
  });
}
