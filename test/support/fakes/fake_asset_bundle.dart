import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle(this._assets);

  final Map<String, String> _assets;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return _assets[key] ?? (throw FlutterError('Asset not found: $key'));
  }

  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError();
  }
}
