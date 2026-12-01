import 'package:flutter_rasp_example/main.dart';
import 'package:flutter_rasp_example/screens/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(policy: rasp.policy),
            ScreenCaptureSection(notifier: screenCapture),
            SslPinningSection(notifier: sslPinning),
            RaspReporterSection(notifier: reporter),
            ControlStrip(notifier: rasp),
            ThreatStatusBar(notifier: rasp),
            Expanded(child: MonitorConsole(notifier: monitor)),
          ],
        ),
      ),
    );
  }
}
