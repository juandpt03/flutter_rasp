import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Minimal [AssetBundle] fake for unit testing.
class FakeAssetBundle extends CachingAssetBundle {
  final Map<String, String> _assets;

  FakeAssetBundle(this._assets);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return _assets[key] ?? (throw FlutterError('Asset not found: $key'));
  }

  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError();
  }
}
