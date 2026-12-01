import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';

import '../../../support/test_certificate.dart';

const _passphrase = 'test_passphrase_2024';

const _testIterations = 1000;

Uint8List _encryptForTest(
  String pem,
  String passphrase, {
  int iterations = _testIterations,
}) {
  final random = Random.secure();
  final salt = Uint8List.fromList(
    List.generate(32, (_) => random.nextInt(256)),
  );
  final iv = Uint8List.fromList(List.generate(12, (_) => random.nextInt(256)));

  final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
    ..init(Pbkdf2Parameters(salt, iterations, 32));
  final key = derivator.process(Uint8List.fromList(utf8.encode(passphrase)));

  final cipher = GCMBlockCipher(AESEngine())
    ..init(true, AEADParameters(KeyParameter(key), 128, iv, Uint8List(0)));
  final ciphertextWithTag = cipher.process(
    Uint8List.fromList(utf8.encode(pem)),
  );

  final buffer = BytesBuilder(copy: false)
    ..add([0x52, 0x41, 0x53, 0x50])
    ..addByte(1)
    ..add([
      (iterations >> 24) & 0xFF,
      (iterations >> 16) & 0xFF,
      (iterations >> 8) & 0xFF,
      iterations & 0xFF,
    ])
    ..add(salt)
    ..add(iv)
    ..add(ciphertextWithTag);
  return buffer.toBytes();
}

void main() {
  group('CertificateDecryptor', () {
    test('decrypts a valid encrypted certificate', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      final decrypted = CertificateDecryptor.decrypt(encrypted, _passphrase);
      expect(utf8.decode(decrypted), equals(testCertificatePem));
    });

    test('decrypted bytes match original UTF-8 encoding', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      final decrypted = CertificateDecryptor.decrypt(encrypted, _passphrase);
      expect(
        decrypted,
        equals(Uint8List.fromList(utf8.encode(testCertificatePem))),
      );
    });

    test('throws ArgumentError on wrong passphrase', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      expect(
        () => CertificateDecryptor.decrypt(encrypted, 'wrong_passphrase'),
        throwsA(isA<RaspException>()),
      );
    });

    test('throws FormatException on data too small', () {
      expect(
        () => CertificateDecryptor.decrypt(Uint8List(10), _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('throws FormatException on missing RASP header', () {
      final bad = Uint8List(100);
      bad[0] = 0xFF;
      expect(
        () => CertificateDecryptor.decrypt(bad, _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('throws FormatException on unsupported version', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      encrypted[4] = 99;
      expect(
        () => CertificateDecryptor.decrypt(encrypted, _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('throws ArgumentError on corrupted ciphertext', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      encrypted[60] ^= 0xFF;
      expect(
        () => CertificateDecryptor.decrypt(encrypted, _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('throws ArgumentError on corrupted GCM tag', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase);
      encrypted[encrypted.length - 1] ^= 0xFF;
      expect(
        () => CertificateDecryptor.decrypt(encrypted, _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('rejects a zero iteration count', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase)
        ..setRange(5, 9, [0, 0, 0, 0]);
      expect(
        () => CertificateDecryptor.decrypt(encrypted, _passphrase),
        throwsA(isA<RaspException>()),
      );
    });

    test('rejects an oversized iteration count without deriving', () {
      final encrypted = _encryptForTest(testCertificatePem, _passphrase)
        ..setRange(5, 9, [0xFF, 0xFF, 0xFF, 0xFF]);
      final watch = Stopwatch()..start();
      expect(
        () => CertificateDecryptor.decrypt(encrypted, _passphrase),
        throwsA(isA<RaspException>()),
      );
      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('works with different iteration counts', () {
      for (final iterations in [1000, 5000, 10000]) {
        final encrypted = _encryptForTest(
          testCertificatePem,
          _passphrase,
          iterations: iterations,
        );
        final decrypted = CertificateDecryptor.decrypt(encrypted, _passphrase);
        expect(utf8.decode(decrypted), equals(testCertificatePem));
      }
    });

    test('works with short PEM content', () {
      const shortPem =
          '-----BEGIN CERTIFICATE-----\nABC\n'
          '-----END CERTIFICATE-----';
      final encrypted = _encryptForTest(shortPem, _passphrase);
      final decrypted = CertificateDecryptor.decrypt(encrypted, _passphrase);
      expect(utf8.decode(decrypted), equals(shortPem));
    });

    test('works with empty passphrase', () {
      final encrypted = _encryptForTest(testCertificatePem, '');
      final decrypted = CertificateDecryptor.decrypt(encrypted, '');
      expect(utf8.decode(decrypted), equals(testCertificatePem));
    });
  });
}
