import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('RaspConfigKeys keep the map keys of the public toMap contract', () {
    expect(
      [
        RaspConfigKeys.enabledThreats,
        RaspConfigKeys.exitThreats,
        RaspConfigKeys.monitoringInterval,
        RaspConfigKeys.androidConfig,
        RaspConfigKeys.iosConfig,
        RaspConfigKeys.signingCertHashes,
        RaspConfigKeys.supportedStores,
        RaspConfigKeys.teamId,
        RaspConfigKeys.bundleIds,
      ],
      [
        'enabledThreats',
        'exitThreats',
        'monitoringInterval',
        'androidConfig',
        'iosConfig',
        'signingCertHashes',
        'supportedStores',
        'teamId',
        'bundleIds',
      ],
    );
  });
}
