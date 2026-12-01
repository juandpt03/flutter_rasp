import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';
import 'package:flutter_rasp_example/notifiers/notifiers.dart';
import 'package:flutter_rasp_example/screens/screens.dart';
import 'package:material_ui/material_ui.dart';

final MonitorNotifier monitor = MonitorNotifier();
final RaspNotifier rasp = RaspNotifier(monitor: monitor);
final ScreenCaptureNotifier screenCapture = ScreenCaptureNotifier();
final SslPinningNotifier sslPinning = SslPinningNotifier();
final RaspReporterNotifier reporter = RaspReporterNotifier(monitor: monitor);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await _initSecurity();
    monitor.addSystemMessage(AppStrings.raspInitialized);
  } on Object catch (error, stackTrace) {
    debugPrint('RASP init failed: $error\n$stackTrace');
    runApp(_FatalErrorApp(error: error, stackTrace: stackTrace));
    return;
  }

  runApp(const _ExampleApp());
}

Future<void> _initSecurity() async {
  await SslPinningClient.createContext(
    const SslPinningConfig(
      certificateAssetPaths: [ExampleConfig.encryptedCertificateAsset],
      passphrase: ExampleConfig.certificatePassphrase,
    ),
  );

  await FlutterRasp.instance.initialize(
    config: RaspConfig(
      policy: rasp.policy,
      monitoringInterval: ExampleConfig.monitoringInterval,
      androidConfig: const AndroidRaspConfig(
        signingCertHashes: [ExampleConfig.signingCertHash],
      ),
      iosConfig: const IosRaspConfig(
        teamId: ExampleConfig.iosTeamId,
        bundleIds: [ExampleConfig.iosBundleId],
      ),
    ),
    onThreatDetected: rasp.updateThreats,
    reporter: ReporterConfig(
      endpoint: ExampleConfig.reportEndpoint,
      headers: const {ExampleConfig.projectIdHeader: ExampleConfig.projectId},
    ),
  );
}

class _ExampleApp extends StatelessWidget {
  const _ExampleApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      ),
      home: const HomePage(),
    );
  }
}

class _FatalErrorApp extends StatelessWidget {
  const _FatalErrorApp({required this.error, required this.stackTrace});

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.startFailed,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  error.toString(),
                  style: const TextStyle(color: Color(0xFFFF8A80)),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: SelectableText(
                      stackTrace.toString(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
