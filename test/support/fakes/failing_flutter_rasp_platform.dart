import 'package:flutter_rasp/flutter_rasp.dart';

import 'fake_flutter_rasp_platform.dart';

class FailingFlutterRaspPlatform extends FakeFlutterRaspPlatform {
  @override
  Future<void> startMonitoring(RaspConfig config) async {
    throw RaspException.unknown(message: 'simulated native failure');
  }
}
