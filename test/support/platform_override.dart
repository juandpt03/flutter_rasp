import 'package:flutter_rasp/src/app/app.dart';
import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

T usePlatform<T extends FlutterRaspPlatform>(T platform) {
  final previous = RaspDependency.platform;
  RaspDependency.platform = platform;
  addTearDown(() => RaspDependency.platform = previous);
  return platform;
}
