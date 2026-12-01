import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_asset_bundle.dart';
import '../../../support/fakes/fake_secure_storage.dart';
import '../../../support/test_certificate.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SslPinningClient', () {
    late FakeAssetBundle fakeBundle;

    setUp(() {
      fakeBundle = FakeAssetBundle({
        'assets/certs/test.pem': testCertificatePem,
      });
    });

    test('createContext() returns a SecurityContext with valid PEM', () async {
      const config = SslPinningConfig(
        certificateAssetPaths: ['assets/certs/test.pem'],
      );
      final context = await SslPinningClient.createContext(
        config,
        bundle: fakeBundle,
      );
      expect(context, isA<SecurityContext>());
    });

    test('createHttpClient() returns an HttpClient', () async {
      const config = SslPinningConfig(
        certificateAssetPaths: ['assets/certs/test.pem'],
      );
      final client = await SslPinningClient.createHttpClient(
        config,
        bundle: fakeBundle,
      );
      expect(client, isA<HttpClient>());
      client.close();
    });

    test('createContext() throws on empty certificates', () async {
      const config = SslPinningConfig(certificateAssetPaths: []);
      expect(
        () => SslPinningClient.createContext(config, bundle: fakeBundle),
        throwsArgumentError,
      );
    });

    test('createContext() throws on invalid PEM content', () async {
      final badBundle = FakeAssetBundle({
        'assets/certs/bad.pem':
            '-----BEGIN CERTIFICATE-----\n'
            'not-valid-base64!!!\n'
            '-----END CERTIFICATE-----',
      });
      const config = SslPinningConfig(
        certificateAssetPaths: ['assets/certs/bad.pem'],
      );
      expect(
        () => SslPinningClient.createContext(config, bundle: badBundle),
        throwsA(isA<TlsException>()),
      );
    });

    test('createContext() throws on missing asset', () async {
      const config = SslPinningConfig(
        certificateAssetPaths: ['assets/certs/missing.pem'],
      );
      expect(
        SslPinningClient.createContext(config, bundle: fakeBundle),
        throwsA(isA<FlutterError>()),
      );
    });
  });

  group('SslPinningClient remote flow', () {
    late Uint8List pemBytes;
    late Uint8List updatedPemBytes;
    late RemoteCertificateConfig config;
    late FakeSecureStorage fakeStorage;

    setUp(() {
      pemBytes = Uint8List.fromList(utf8.encode(testCertificatePem));
      updatedPemBytes = Uint8List.fromList(
        utf8.encode('$testCertificatePem\n'),
      );
      config = RemoteCertificateConfig(
        url: Uri.parse('https://cdn.example.com/cert.pem'),
      );
      fakeStorage = FakeSecureStorage();
      CertificateStore.storage = fakeStorage;
      SslPinningClient.invalidateCache();
      SslPinningClient.debugFetchOverride = null;
    });

    tearDown(() {
      CertificateStore.resetStorage();
      SslPinningClient.invalidateCache();
      SslPinningClient.debugFetchOverride = null;
    });

    test('createRemoteContext() throws before downloadCertificate()', () {
      expect(
        () => SslPinningClient.createRemoteContext(config),
        throwsA(
          isA<RaspException>().having(
            (e) => e.errorCode,
            'errorCode',
            RaspErrorCode.noCertificateAvailable,
          ),
        ),
      );
    });

    test('downloadCertificate() stores cert and enables sync access', () async {
      SslPinningClient.debugFetchOverride = (_) async => pemBytes;

      final downloaded = await SslPinningClient.downloadCertificate(config);

      expect(downloaded, isTrue);
      expect(
        SslPinningClient.createRemoteContext(config),
        isA<SecurityContext>(),
      );
      expect(
        SslPinningClient.createRemoteHttpClient(config),
        isA<HttpClient>(),
      );
      expect(SslPinningClient.cachedRemotePem(config), pemBytes);
      expect(fakeStorage.values, hasLength(1));
    });

    test('downloadCertificate() always replaces the stored copy', () async {
      SslPinningClient.debugFetchOverride = (_) async => pemBytes;
      await SslPinningClient.downloadCertificate(config);
      final firstStored = fakeStorage.values.values.single;

      SslPinningClient.debugFetchOverride = (_) async => updatedPemBytes;
      final downloaded = await SslPinningClient.downloadCertificate(config);

      expect(downloaded, isTrue);
      expect(fakeStorage.values.values.single, isNot(firstStored));
      expect(SslPinningClient.cachedRemotePem(config), updatedPemBytes);
    });

    test('download failure falls back to the stored copy', () async {
      SslPinningClient.debugFetchOverride = (_) async => pemBytes;
      await SslPinningClient.downloadCertificate(config);

      SslPinningClient.invalidateCache();
      SslPinningClient.debugFetchOverride = (_) async =>
          throw const SocketException('offline');

      final downloaded = await SslPinningClient.downloadCertificate(config);

      expect(downloaded, isFalse);
      expect(
        SslPinningClient.createRemoteContext(config),
        isA<SecurityContext>(),
      );
    });

    test('download failure with nothing stored throws', () async {
      SslPinningClient.debugFetchOverride = (_) async =>
          throw const SocketException('offline');

      expect(
        SslPinningClient.downloadCertificate(config),
        throwsA(
          isA<RaspException>().having(
            (e) => e.errorCode,
            'errorCode',
            RaspErrorCode.certificateDownloadFailed,
          ),
        ),
      );
    });

    test('downloadCertificate() rejects invalid certificate bytes', () async {
      SslPinningClient.debugFetchOverride = (_) async =>
          Uint8List.fromList(utf8.encode('not a cert'));

      expect(
        SslPinningClient.downloadCertificate(config),
        throwsA(
          isA<RaspException>().having(
            (e) => e.errorCode,
            'errorCode',
            RaspErrorCode.certificateDownloadFailed,
          ),
        ),
      );
    });

    test('clearRemoteCertificate() removes stored and cached copies', () async {
      SslPinningClient.debugFetchOverride = (_) async => pemBytes;
      await SslPinningClient.downloadCertificate(config);

      await SslPinningClient.clearRemoteCertificate(config);

      expect(fakeStorage.values, isEmpty);
      expect(SslPinningClient.cachedRemotePem(config), isNull);
      expect(
        () => SslPinningClient.createRemoteContext(config),
        throwsA(isA<RaspException>()),
      );
    });
  });
}
