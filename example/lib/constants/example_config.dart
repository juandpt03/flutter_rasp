import 'package:flutter_rasp_example/backend_host.dart';

abstract final class ExampleConfig {
  static const plainCertificateAsset = 'assets/certs/api.github.com.pem';
  static const encryptedCertificateAsset = 'assets/certs/api.github.com.enc';
  static const certificatePassphrase = 'flutter_rasp';
  static const pinnedUrl = 'https://api.github.com/zen';
  static const signingCertHash =
      '00:AA:11:BB:22:CC:33:DD:44:EE:55:FF:66:AA:77:BB'
      ':88:CC:99:DD:00:11:FF:22:AA:33:BB:44:CC:55:DD:66';
  static const iosTeamId = 'MY7L634927';
  static const iosBundleId = 'com.juandpt.flutterRaspExample';
  static const projectIdHeader = 'X-Project-Id';
  static const projectId = 'flutter_rasp_example';
  static const manualErrorHint = 'simulated:button-press';
  static const backendPort = 8787;
  static const monitoringInterval = Duration(seconds: 5);
  static const reporterHttpTimeout = Duration(milliseconds: 1200);
  static const requestTimeout = Duration(seconds: 15);

  static Uri get reportEndpoint =>
      Uri.parse('http://$backendHost:$backendPort/v1/ingest');

  static Uri get remoteCertificateUrl =>
      Uri.parse('http://$backendHost:$backendPort/cert.enc');
}
