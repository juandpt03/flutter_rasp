import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('IosRaspConfig toMap sends the team and bundle identifiers', () {
    const config = IosRaspConfig(
      teamId: 'A1B2C3D4E5',
      bundleIds: ['com.example.app'],
    );

    expect(config.toMap(), {
      'teamId': 'A1B2C3D4E5',
      'bundleIds': ['com.example.app'],
    });
  });
}
