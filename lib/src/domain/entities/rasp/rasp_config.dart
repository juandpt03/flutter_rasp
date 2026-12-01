import 'package:flutter_rasp/src/domain/converters/converters.dart';
import 'package:flutter_rasp/src/domain/entities/rasp/android_config.dart';
import 'package:flutter_rasp/src/domain/entities/rasp/ios_config.dart';
import 'package:flutter_rasp/src/domain/entities/rasp/rasp_config_keys.dart';
import 'package:flutter_rasp/src/domain/entities/rasp/threat_policy.dart';
import 'package:flutter_rasp/src/domain/enums/enums.dart';
import 'package:flutter_rasp/src/domain/errors/errors.dart';

/// Configuration for `FlutterRasp.initialize`.
///
/// Controls which threats to monitor, the enforcement policy,
/// the monitoring interval, and platform-specific settings.
class RaspConfig {
  const RaspConfig({
    this.enabledThreats = const {},
    this.policy = ThreatPolicy.none,
    this.monitoringInterval = const Duration(seconds: 10),
    this.androidConfig,
    this.iosConfig,
  });

  static const defaultConfig = RaspConfig();

  static const Duration minInterval = Duration(seconds: 1);

  static const _hashSeparator = ':';

  /// An empty set enables all threats.
  ///
  /// Threats in [ThreatPolicy.exitThreats] are always monitored, even
  /// when they are not listed here, so the policy is always enforced.
  final Set<Threat> enabledThreats;

  final ThreatPolicy policy;

  /// Clamped to [minInterval].
  final Duration monitoringInterval;

  final AndroidRaspConfig? androidConfig;

  final IosRaspConfig? iosConfig;

  Set<Threat> get _resolvedThreats => enabledThreats.isEmpty
      ? Threat.active
      : enabledThreats.union(policy.exitThreats).intersection(Threat.active);

  void validate() {
    if (androidConfig case final android?) _verifyAndroid(android);
    if (iosConfig case final ios?) _verifyIos(ios);
  }

  Map<String, dynamic> toMap() {
    final effectiveInterval = monitoringInterval < minInterval
        ? minInterval
        : monitoringInterval;
    return {
      RaspConfigKeys.enabledThreats: _resolvedThreats
          .map((threat) => threat.name)
          .toList(),
      RaspConfigKeys.exitThreats: policy.exitThreats
          .intersection(Threat.active)
          .map((threat) => threat.name)
          .toList(),
      RaspConfigKeys.monitoringInterval: effectiveInterval.inMilliseconds,
      if (androidConfig case final android?)
        RaspConfigKeys.androidConfig: android.toMap(),
      if (iosConfig case final ios?) RaspConfigKeys.iosConfig: ios.toMap(),
    };
  }

  static void _verifyAndroid(AndroidRaspConfig config) {
    if (HostPlatform.current != HostPlatform.android) return;
    if (config.signingCertHashes.isEmpty) {
      throw RaspException.emptySigningHashes();
    }
    for (final hash in config.signingCertHashes) {
      final cleaned = hash.replaceAll(_hashSeparator, '');
      if (!hashConverter.isValidSha256Format(cleaned)) {
        throw RaspException.invalidHashFormat();
      }
    }
  }

  static void _verifyIos(IosRaspConfig config) {
    if (HostPlatform.current != HostPlatform.ios) return;
    if (config.teamId.isEmpty) {
      throw RaspException.emptyTeamId();
    }
    if (config.bundleIds.isEmpty) {
      throw RaspException.emptyBundleIds();
    }
  }
}
