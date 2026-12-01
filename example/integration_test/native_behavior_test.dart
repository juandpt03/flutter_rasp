import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<Uint8List> pem() async => Uint8List.fromList(
    utf8.encode(await rootBundle.loadString('assets/certs/api.github.com.pem')),
  );

  testWidgets('reporter accepts a PEM chain with several certificates', (
    tester,
  ) async {
    final single = await pem();
    final chain = Uint8List.fromList([...single, 10, ...single]);
    await RaspReporter.instance.initialize(
      ReporterConfig(
        endpoint: Uri.parse('https://example.com/ingest'),
        pinnedCertPem: chain,
      ),
    );
    expect(RaspReporter.instance.isInitialized, isTrue);
    await RaspReporter.instance.dispose();
  });

  testWidgets('reporter rejects a PEM without certificates', (tester) async {
    await expectLater(
      RaspReporter.instance.initialize(
        ReporterConfig(
          endpoint: Uri.parse('https://example.com/ingest'),
          pinnedCertPem: Uint8List.fromList(utf8.encode('not a pem')),
        ),
      ),
      throwsA(
        isA<RaspException>().having(
          (e) => e.errorCode,
          'errorCode',
          RaspErrorCode.invalidCertificateFormat,
        ),
      ),
    );
    expect(RaspReporter.instance.isInitialized, isFalse);
  });

  testWidgets('initialize with reporter works again after dispose', (
    tester,
  ) async {
    final reporter = ReporterConfig(
      endpoint: Uri.parse('https://example.com/ingest'),
    );
    await FlutterRasp.instance.initialize(
      onThreatDetected: (_) {},
      reporter: reporter,
    );
    await FlutterRasp.instance.dispose();
    expect(RaspReporter.instance.isInitialized, isFalse);

    await FlutterRasp.instance.initialize(
      onThreatDetected: (_) {},
      reporter: reporter,
    );
    expect(FlutterRasp.instance.isInitialized, isTrue);
    expect(RaspReporter.instance.isInitialized, isTrue);
    await FlutterRasp.instance.dispose();
  });

  testWidgets('screen capture state follows the applied protection', (
    tester,
  ) async {
    await FlutterRasp.instance.initialize(onThreatDetected: (_) {});
    await FlutterRasp.instance.blockScreenCapture(true);
    expect(await FlutterRasp.instance.isScreenCaptureBlocked(), isTrue);
    await FlutterRasp.instance.blockScreenCapture(false);
    expect(await FlutterRasp.instance.isScreenCaptureBlocked(), isFalse);
    await FlutterRasp.instance.dispose();
  });
}
