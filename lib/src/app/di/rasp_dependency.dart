import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_rasp/src/infrastructure/infrastructure.dart';

abstract final class RaspDependency {
  static FlutterRaspPlatform _platform = PigeonFlutterRasp();

  static FlutterRaspPlatform get platform => _platform;

  static set platform(FlutterRaspPlatform platform) {
    FlutterRaspPlatform.verify(platform);
    _platform = platform;
  }
}
