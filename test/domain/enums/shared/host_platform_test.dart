import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HostPlatform.current', () {
    for (final (target, expected) in const [
      (TargetPlatform.android, HostPlatform.android),
      (TargetPlatform.iOS, HostPlatform.ios),
      (TargetPlatform.macOS, HostPlatform.undefined),
      (TargetPlatform.linux, HostPlatform.undefined),
      (TargetPlatform.windows, HostPlatform.undefined),
      (TargetPlatform.fuchsia, HostPlatform.undefined),
    ]) {
      test('maps ${target.name} to ${expected.name}', () {
        debugDefaultTargetPlatformOverride = target;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        expect(HostPlatform.current, expected);
      });
    }
  });
}
