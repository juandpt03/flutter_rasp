abstract final class AppStrings {
  static const appTitle = 'flutter_rasp · example';
  static const startFailed = 'flutter_rasp example failed to start';
  static const raspInitialized = 'RASP initialized — monitoring active';

  static const headerTitle = 'FLUTTER RASP';
  static const headerVersion = 'v6.1';
  static const headerActive = 'ACTIVE';
  static const activeControls = 'ACTIVE CONTROLS';
  static const reportOnly = '∅ report-only';

  static const scanAll = 'SCAN ALL';
  static const clear = 'CLR';
  static const runningScan = 'Running full scan...';
  static const stateCleared = 'State cleared';
  static const scanWithoutThreats = 'Scan completed — no threats evaluated';

  static const screenCaptureTitle = 'SCREEN CAPTURE';
  static const screenshotsBlocked = 'Screenshots blocked';
  static const screenshotsAllowed = 'Screenshots allowed';
  static const on = 'ON';
  static const off = 'OFF';

  static const reporterTitle = 'SECURITY REPORTER';
  static const forceDartError = 'Force Dart error';
  static const flushPending = 'Flush pending';
  static const forcingDartError = 'Forcing manual Dart error...';
  static const simulatedCrash = 'Simulated crash from example app';
  static const manualErrorSent = 'Sent manual error';
  static const flushingReports = 'Flushing pending reports...';
  static const flushRequested = 'Flush requested';

  static const threatStatusTitle = 'THREAT STATUS';
  static const notScanned = 'NOT SCANNED';

  static const monitorTitle = 'RASP Monitor';
  static const waitingForEvents = 'Waiting for events...';
  static const monitorTag = 'MONITOR';
  static const scanTag = 'SCAN';
  static const safeTag = 'SAFE';
  static const systemTag = 'SYS';

  static const sslPinningTitle = 'SSL PINNING';
  static const sslTapToTest = 'Tap a mode to test';
  static const sslSecure = 'secure';
  static const sslServerError = 'Pin OK, server error';
  static const sslPinMismatch = 'Pin mismatch';
  static const sslPlainGroup = 'LOCAL · PLAIN .PEM (not encrypted)';
  static const sslEncryptedGroup = 'LOCAL · ENCRYPTED .ENC (passphrase)';
  static const sslRemoteGroup = 'REMOTE · DOWNLOADED FROM ENDPOINT';
  static const sslDartIo = 'dart:io';
  static const sslDio = 'Dio';
  static const sslHttp = 'http';
  static const sslDownload = '1. Download';
  static const sslUseRemote = '2. Use remote';
  static const sslModePlain = 'Plain .pem';
  static const sslModeEncrypted = 'Encrypted .enc';
  static const sslModeDownload = 'Download';
  static const sslModeRemote = 'Remote (sync)';
  static const sslDownloaded = 'Downloaded — stored copy replaced';
  static const sslRestored = 'Offline — restored stored copy';

  static String detectedOfTotal(int detected, int total) => '$detected/$total';

  static String eventCount(int count) => '$count events';

  static String logTime(String time) => '[$time] ';

  static String logTag(String tag) => '[$tag] ';

  static String sslTesting(String mode) => 'Testing $mode...';

  static String sslOutcome(String mode, String detail) => '$mode · $detail';

  static String sslPinnedOk(int statusCode) =>
      'Pinned TLS OK — HTTP $statusCode';

  static String sslServerReturned(int statusCode) =>
      'Pin OK, but server returned HTTP $statusCode';

  static String sslMismatchCause(Object cause) => 'Pin mismatch: $cause';

  static String sslNetworkIssue(Object cause) =>
      'Network issue (not a pin failure): $cause';
}
