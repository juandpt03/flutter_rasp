import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp/src/infrastructure/infrastructure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const hostChannel = 'dev.flutter.pigeon.flutter_rasp.FlutterRaspHostApi.';
  const threatsChannel =
      'dev.flutter.pigeon.flutter_rasp.FlutterRaspFlutterApi.onThreatsDetected';
  const codec = FlutterRaspHostApi.pigeonChannelCodec;
  const hexHash =
      'AE:4F:12:31:E0:AF:E1:35:E9:BC:0A:F5:21:AF:9B:C6:'
      '7E:09:76:B1:B4:D6:4E:79:90:DB:AC:30:82:E4:6E:69';

  group('PigeonFlutterRasp', () {
    late PigeonFlutterRasp platform;
    late TestDefaultBinaryMessenger messenger;
    late Map<String, List<Object?>> sent;

    void answer(String method, Future<List<Object?>> Function() reply) {
      final channel = BasicMessageChannel<Object?>(
        '$hostChannel$method',
        codec,
      );
      messenger.setMockDecodedMessageHandler<Object?>(channel, (message) {
        sent[method] = switch (message) {
          final List<Object?> arguments => arguments,
          _ => const [],
        };
        return reply();
      });
      addTearDown(
        () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
      );
    }

    void succeed(String method, [Object? value]) =>
        answer(method, () async => [value]);

    setUp(() {
      platform = PigeonFlutterRasp();
      messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      sent = {};
      addTearDown(() => FlutterRaspFlutterApi.setUp(null));
    });

    test('checkThreat sends the threat name and returns the answer', () async {
      succeed('checkThreat', true);

      expect(await platform.checkThreat('root'), isTrue);
      expect(sent['checkThreat'], ['root']);
    });

    test('scanAll maps every native entry by threat name', () async {
      succeed(
        'scanAll',
        ScanResultMessage(
          results: [
            ThreatResultEntry(threatName: 'root', detected: true),
            ThreatResultEntry(threatName: 'vpn', detected: false),
          ],
        ),
      );

      expect(await platform.scanAll(['root', 'vpn']), {
        'root': true,
        'vpn': false,
      });
      expect(sent['scanAll'], [
        ['root', 'vpn'],
      ]);
    });

    test('startMonitoring sends the resolved configuration', () async {
      succeed('startMonitoring');

      await platform.startMonitoring(
        const RaspConfig(
          enabledThreats: {Threat.root},
          policy: ThreatPolicy(exitThreats: {Threat.hook}),
          monitoringInterval: Duration(milliseconds: 200),
          androidConfig: AndroidRaspConfig(
            signingCertHashes: [hexHash],
            supportedStores: ['com.example.store'],
          ),
          iosConfig: IosRaspConfig(
            teamId: 'A1B2C3D4E5',
            bundleIds: ['com.example.app'],
          ),
        ),
      );

      final message = sent['startMonitoring']?.single;
      expect(
        message,
        isA<RaspConfigMessage>()
            .having(
              (config) => config.enabledThreats,
              'enabledThreats',
              unorderedEquals(['root', 'hook']),
            )
            .having((config) => config.exitThreats, 'exitThreats', ['hook'])
            .having(
              (config) => config.monitoringIntervalMs,
              'monitoringIntervalMs',
              RaspConfig.minInterval.inMilliseconds,
            )
            .having(
              (config) => config.androidConfig?.signingCertHashes,
              'signingCertHashes',
              [hashConverter.fromSha256toBase64(hexHash)],
            )
            .having(
              (config) => config.androidConfig?.supportedStores,
              'supportedStores',
              ['com.example.store'],
            )
            .having(
              (config) => config.iosConfig?.teamId,
              'teamId',
              'A1B2C3D4E5',
            )
            .having((config) => config.iosConfig?.bundleIds, 'bundleIds', [
              'com.example.app',
            ]),
      );
    });

    test('startMonitoring omits the platform configs that are unset', () async {
      succeed('startMonitoring');

      await platform.startMonitoring(RaspConfig.defaultConfig);

      expect(
        sent['startMonitoring']?.single,
        isA<RaspConfigMessage>()
            .having(
              (config) => config.enabledThreats,
              'enabledThreats',
              unorderedEquals(Threat.active.map((threat) => threat.name)),
            )
            .having((config) => config.exitThreats, 'exitThreats', isEmpty)
            .having((config) => config.androidConfig, 'androidConfig', isNull)
            .having((config) => config.iosConfig, 'iosConfig', isNull),
      );
    });

    test('threats reported by native reach the threat stream', () async {
      succeed('startMonitoring');
      await platform.startMonitoring(RaspConfig.defaultConfig);
      final threats = platform.threatStream.first;

      await messenger.handlePlatformMessage(
        threatsChannel,
        codec.encodeMessage(<Object?>[
          ['root', 'vpn'],
        ]),
        (_) {},
      );

      expect(await threats, ['root', 'vpn']);
    });

    test('screen protections send the requested state', () async {
      succeed('blockScreenCapture');
      succeed('blockOverlays');
      succeed('isScreenCaptureBlocked', true);

      await platform.blockScreenCapture(enabled: true);
      await platform.blockOverlays(enabled: false);

      expect(sent['blockScreenCapture'], [true]);
      expect(sent['blockOverlays'], [false]);
      expect(await platform.isScreenCaptureBlocked(), isTrue);
    });

    test('initReporter sends the reporter configuration', () async {
      succeed('initReporter');

      await platform.initReporter(
        ReporterConfig(
          endpoint: Uri.parse('https://example.com/ingest'),
          headers: const {'X-Key': 'value'},
          hmacKey: 'secret',
          retryBackoffs: const [Duration(seconds: 1)],
          captureFlutterErrors: true,
          userId: 'user-1',
        ),
      );

      expect(
        sent['initReporter']?.single,
        isA<ReporterConfigMessage>()
            .having(
              (config) => config.endpoint,
              'endpoint',
              'https://example.com/ingest',
            )
            .having((config) => config.headers, 'headers', {'X-Key': 'value'})
            .having((config) => config.hmacKey, 'hmacKey', 'secret')
            .having((config) => config.pinnedCertPem, 'pinnedCertPem', isNull)
            .having((config) => config.exitTimeoutMs, 'exitTimeoutMs', 1500)
            .having((config) => config.httpTimeoutMs, 'httpTimeoutMs', 1200)
            .having((config) => config.retryBackoffsMs, 'retryBackoffsMs', [
              1000,
            ])
            .having(
              (config) => config.captureFlutterErrors,
              'captureFlutterErrors',
              isTrue,
            )
            .having(
              (config) => config.capturePlatformErrors,
              'capturePlatformErrors',
              isFalse,
            )
            .having((config) => config.userId, 'userId', 'user-1'),
      );
    });

    test('reporter calls forward their payloads', () async {
      succeed('addBreadcrumb');
      succeed('captureError');
      succeed('setReporterUserId');
      succeed('flushReporter');
      succeed('disposeReporter');
      succeed('stopMonitoring');

      await platform.addBreadcrumb(
        timestampMs: 42,
        category: 'ui',
        level: 'info',
        message: 'tapped',
        dataJson: '{}',
      );
      await platform.captureError(event: 'dartError', message: 'boom');
      await platform.setReporterUserId('user-1');
      await platform.flushReporter();
      await platform.disposeReporter();
      await platform.stopMonitoring();

      expect(
        sent['addBreadcrumb']?.single,
        isA<BreadcrumbMessage>()
            .having((crumb) => crumb.timestampMs, 'timestampMs', 42)
            .having((crumb) => crumb.category, 'category', 'ui')
            .having((crumb) => crumb.level, 'level', 'info')
            .having((crumb) => crumb.message, 'message', 'tapped')
            .having((crumb) => crumb.dataJson, 'dataJson', '{}'),
      );
      expect(
        sent['captureError']?.single,
        isA<CaptureErrorMessage>()
            .having((error) => error.event, 'event', 'dartError')
            .having((error) => error.message, 'message', 'boom')
            .having((error) => error.stackTrace, 'stackTrace', isNull)
            .having((error) => error.library, 'library', isNull),
      );
      expect(sent['setReporterUserId'], ['user-1']);
      expect(
        sent.keys,
        containsAll(['flushReporter', 'disposeReporter', 'stopMonitoring']),
      );
    });

    test('a native error becomes a RaspException with its code', () async {
      answer(
        'stopMonitoring',
        () async => ['MONITORING_NOT_ACTIVE', 'not running', null],
      );

      await expectLater(
        platform.stopMonitoring(),
        throwsA(
          isA<RaspException>()
              .having(
                (error) => error.errorCode,
                'errorCode',
                RaspErrorCode.monitoringNotActive,
              )
              .having((error) => error.message, 'message', 'not running'),
        ),
      );
    });

    testWidgets('a call that native never answers times out', (tester) async {
      final pending = Completer<List<Object?>>();
      answer('checkThreat', () => pending.future);

      final outcome = expectLater(
        platform.checkThreat('root'),
        throwsA(
          isA<RaspException>().having(
            (error) => error.errorCode,
            'errorCode',
            RaspErrorCode.timeout,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 31));

      await outcome;
    });
  });
}
