import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AndroidRaspConfig', () {
    const hexHash =
        'AE:4F:12:31:E0:AF:E1:35:E9:BC:0A:F5:21:AF:9B:C6:'
        '7E:09:76:B1:B4:D6:4E:79:90:DB:AC:30:82:E4:6E:69';

    test('trusts the default stores unless they are replaced', () {
      const defaults = AndroidRaspConfig(signingCertHashes: [hexHash]);
      const custom = AndroidRaspConfig(
        signingCertHashes: [hexHash],
        supportedStores: ['com.example.store'],
      );

      expect(
        defaults.supportedStores,
        AndroidRaspConfig.defaultSupportedStores,
      );
      expect(custom.supportedStores, ['com.example.store']);
    });

    test('toMap sends the signing hashes as Base64', () {
      const config = AndroidRaspConfig(
        signingCertHashes: [hexHash],
        supportedStores: ['com.example.store'],
      );

      expect(config.toMap(), {
        'signingCertHashes': [hashConverter.fromSha256toBase64(hexHash)],
        'supportedStores': ['com.example.store'],
      });
    });

    test('toMap rejects a hash that is not SHA-256 hex', () {
      const config = AndroidRaspConfig(signingCertHashes: ['not-a-hash']);

      expect(config.toMap, throwsFormatException);
    });
  });
}
