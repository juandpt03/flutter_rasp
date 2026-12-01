import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/failing_secure_storage.dart';
import '../../../support/fakes/fake_secure_storage.dart';

void main() {
  group('CertificateStore', () {
    late FakeSecureStorage storage;
    late Uint8List bytes;

    setUp(() {
      storage = FakeSecureStorage();
      bytes = Uint8List.fromList([1, 2, 3]);
      CertificateStore.storage = storage;
      addTearDown(CertificateStore.resetStorage);
    });

    test('save stores the bytes as Base64 under a prefixed key', () async {
      final saved = await CertificateStore.save(bytes, key: 'abc');

      expect(saved, isTrue);
      expect(storage.values, {'flutter_rasp_cert_abc': base64Encode(bytes)});
    });

    test('save skips the write when the same bytes are stored', () async {
      await CertificateStore.save(bytes, key: 'abc');

      expect(await CertificateStore.save(bytes, key: 'abc'), isFalse);
    });

    test('load returns the stored bytes', () async {
      await CertificateStore.save(bytes, key: 'abc');

      expect(await CertificateStore.load(key: 'abc'), bytes);
    });

    test('load returns null when nothing is stored', () async {
      expect(await CertificateStore.load(key: 'missing'), isNull);
    });

    test('load returns null when the storage fails', () async {
      CertificateStore.storage = FailingSecureStorage();

      expect(await CertificateStore.load(key: 'abc'), isNull);
    });

    test('clear removes the stored bytes', () async {
      await CertificateStore.save(bytes, key: 'abc');

      await CertificateStore.clear(key: 'abc');

      expect(storage.values, isEmpty);
    });
  });
}
