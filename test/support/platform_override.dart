// ignore: implementation_imports
import 'package:flutter_rasp/src/flutter_rasp_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

T usePlatform<T extends FlutterRaspPlatform>(T platform) {
  final previous = FlutterRaspPlatform.instance;
  FlutterRaspPlatform.instance = platform;
  addTearDown(() => FlutterRaspPlatform.instance = previous);
  return platform;
}
