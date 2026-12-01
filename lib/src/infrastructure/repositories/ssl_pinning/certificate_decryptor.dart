import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:pointycastle/export.dart';

/// Decrypts PEM certificates encrypted with the RASP Certificate Encryptor.
class CertificateDecryptor {
  const CertificateDecryptor._();

  /// Upper bound for the PBKDF2 iteration count read from the header.
  /// Far above what the Certificate Encryptor produces, but low enough
  /// that a tampered header can't stall decryption for hours.
  static const maxIterations = 10000000;

  static const List<int> _magic = [0x52, 0x41, 0x53, 0x50];
  static const _currentVersion = 1;
  static const _versionOffset = 4;
  static const _iterationsOffset = 5;
  static const _saltOffset = 9;
  static const _saltLen = 32;
  static const _ivLen = 12;
  static const _tagBits = 128;
  static const int _tagLen = _tagBits ~/ 8;
  static const _keyLen = 32;
  static const _hmacBlockLen = 64;
  static const int _headerSize = _saltOffset + _saltLen + _ivLen;

  static Uint8List decrypt(Uint8List data, String passphrase) {
    _validateHeader(data);

    final iterations = _readUint32BE(data, _iterationsOffset);
    if (iterations < 1 || iterations > maxIterations) {
      throw RaspException.invalidEncryptedCertificate(
        'Unsupported PBKDF2 iteration count: $iterations '
        '(expected 1 to $maxIterations).',
      );
    }
    final salt = Uint8List.sublistView(
      data,
      _saltOffset,
      _saltOffset + _saltLen,
    );
    final iv = Uint8List.sublistView(data, _headerSize - _ivLen, _headerSize);
    final ciphertextWithTag = Uint8List.sublistView(data, _headerSize);

    final key = _deriveKey(passphrase, salt, iterations);

    try {
      return _decryptAesGcm(ciphertextWithTag, key, iv);
    } on InvalidCipherTextException {
      throw RaspException.invalidEncryptedCertificate();
    }
  }

  static Uint8List _deriveKey(
    String passphrase,
    Uint8List salt,
    int iterations,
  ) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), _hmacBlockLen))
      ..init(Pbkdf2Parameters(salt, iterations, _keyLen));
    return derivator.process(Uint8List.fromList(utf8.encode(passphrase)));
  }

  static Uint8List _decryptAesGcm(
    Uint8List ciphertextWithTag,
    Uint8List key,
    Uint8List iv,
  ) {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(KeyParameter(key), _tagBits, iv, Uint8List(0)),
      );
    return cipher.process(ciphertextWithTag);
  }

  static void _validateHeader(Uint8List data) {
    const minimumSize = _headerSize + _tagLen;
    if (data.length < minimumSize) {
      throw RaspException.invalidEncryptedCertificate(
        'File too small (${data.length} bytes, minimum $minimumSize).',
      );
    }
    for (var index = 0; index < _magic.length; index++) {
      if (data[index] != _magic[index]) {
        throw RaspException.invalidEncryptedCertificate(
          'Missing RASP header. '
          'Ensure the file was encrypted with the Certificate Encryptor tool.',
        );
      }
    }
    final version = data[_versionOffset];
    if (version != _currentVersion) {
      throw RaspException.invalidEncryptedCertificate(
        'Unsupported format version: $version (expected: $_currentVersion).',
      );
    }
  }

  static int _readUint32BE(Uint8List data, int offset) {
    return (data[offset] << 24) |
        (data[offset + 1] << 16) |
        (data[offset + 2] << 8) |
        data[offset + 3];
  }
}
