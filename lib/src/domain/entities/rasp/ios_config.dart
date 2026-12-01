import 'package:flutter_rasp/src/domain/entities/rasp/rasp_config_keys.dart';

/// iOS-specific configuration for repackaging detection.
class IosRaspConfig {
  const IosRaspConfig({required this.teamId, required this.bundleIds});

  /// Apple Developer Team ID (e.g. `'A1B2C3D4E5'`).
  final String teamId;

  /// Expected bundle identifiers (e.g. `['com.example.app']`).
  final List<String> bundleIds;

  Map<String, dynamic> toMap() => {
    RaspConfigKeys.teamId: teamId,
    RaspConfigKeys.bundleIds: bundleIds,
  };
}
