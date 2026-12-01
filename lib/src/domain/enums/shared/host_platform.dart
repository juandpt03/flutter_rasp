import 'package:flutter/foundation.dart';

enum HostPlatform {
  android,
  ios,
  undefined;

  static HostPlatform get current => switch (defaultTargetPlatform) {
    TargetPlatform.android => android,
    TargetPlatform.iOS => ios,
    _ => undefined,
  };
}
