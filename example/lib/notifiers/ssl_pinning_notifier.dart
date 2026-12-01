import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_rasp/flutter_rasp.dart';
import 'package:flutter_rasp_example/constants/constants.dart';
import 'package:http/io_client.dart';

enum SslPinningStatus { idle, testing, success, warning, failure }

enum SslPinningMode {
  plainPem(AppStrings.sslModePlain),
  encrypted(AppStrings.sslModeEncrypted),
  download(AppStrings.sslModeDownload),
  remote(AppStrings.sslModeRemote),
  undefined('');

  const SslPinningMode(this.label);

  final String label;
}

class SslPinningNotifier extends ValueNotifier<SslPinningStatus> {
  SslPinningNotifier() : super(SslPinningStatus.idle);

  static const _plainConfig = SslPinningConfig(
    certificateAssetPaths: [ExampleConfig.plainCertificateAsset],
  );

  static const _encryptedConfig = SslPinningConfig(
    certificateAssetPaths: [ExampleConfig.encryptedCertificateAsset],
    passphrase: ExampleConfig.certificatePassphrase,
  );

  static final _remoteConfig = RemoteCertificateConfig(
    url: ExampleConfig.remoteCertificateUrl,
    passphrase: ExampleConfig.certificatePassphrase,
  );

  static final Uri _pinnedUri = Uri.parse(ExampleConfig.pinnedUrl);

  static const _firstSuccessStatus = 200;
  static const _firstRedirectStatus = 300;

  String lastError = '';
  String lastMessage = '';
  SslPinningMode lastMode = SslPinningMode.undefined;

  Future<void> testPlainDartIo() =>
      _testDartIo(_plainConfig, SslPinningMode.plainPem);

  Future<void> testPlainDio() =>
      _testDio(_plainConfig, SslPinningMode.plainPem);

  Future<void> testPlainHttp() =>
      _testHttp(_plainConfig, SslPinningMode.plainPem);

  Future<void> testEncryptedDartIo() =>
      _testDartIo(_encryptedConfig, SslPinningMode.encrypted);

  Future<void> testEncryptedDio() =>
      _testDio(_encryptedConfig, SslPinningMode.encrypted);

  Future<void> testEncryptedHttp() =>
      _testHttp(_encryptedConfig, SslPinningMode.encrypted);

  Future<void> downloadCertificate() => _run(SslPinningMode.download, () async {
    final downloaded = await SslPinningClient.downloadCertificate(
      _remoteConfig,
    );
    lastMessage = downloaded
        ? AppStrings.sslDownloaded
        : AppStrings.sslRestored;
    value = SslPinningStatus.success;
  });

  Future<void> testRemote() => _run(
    SslPinningMode.remote,
    () => _request(SslPinningClient.createRemoteHttpClient(_remoteConfig)),
  );

  void reset() {
    lastError = '';
    lastMessage = '';
    lastMode = SslPinningMode.undefined;
    value = SslPinningStatus.idle;
  }

  Future<void> _testDartIo(SslPinningConfig config, SslPinningMode mode) =>
      _run(mode, () async {
        final client = await SslPinningClient.createHttpClient(config);
        await _request(client);
      });

  Future<void> _testDio(SslPinningConfig config, SslPinningMode mode) =>
      _run(mode, () async {
        final client = await SslPinningClient.createHttpClient(config);
        final dio = Dio()
          ..httpClientAdapter = IOHttpClientAdapter(
            createHttpClient: () => client,
          );
        try {
          final response = await dio
              .get<Object?>(
                ExampleConfig.pinnedUrl,
                options: Options(validateStatus: (_) => true),
              )
              .timeout(ExampleConfig.requestTimeout);
          _finish(response.statusCode ?? 0);
        } finally {
          dio.close();
        }
      });

  Future<void> _testHttp(SslPinningConfig config, SslPinningMode mode) =>
      _run(mode, () async {
        final httpClient = IOClient(
          await SslPinningClient.createHttpClient(config),
        );
        try {
          final response = await httpClient
              .get(_pinnedUri)
              .timeout(ExampleConfig.requestTimeout);
          _finish(response.statusCode);
        } finally {
          httpClient.close();
        }
      });

  Future<void> _request(HttpClient client) async {
    try {
      final request = await client
          .getUrl(_pinnedUri)
          .timeout(ExampleConfig.requestTimeout);
      final response = await request.close().timeout(
        ExampleConfig.requestTimeout,
      );
      await response
          .transform(utf8.decoder)
          .join()
          .timeout(ExampleConfig.requestTimeout);
      _finish(response.statusCode);
    } finally {
      client.close();
    }
  }

  Future<void> _run(SslPinningMode mode, Future<void> Function() body) async {
    lastError = '';
    lastMessage = '';
    lastMode = mode;
    value = SslPinningStatus.testing;
    try {
      await body();
    } on Object catch (error) {
      _fail(error);
    }
  }

  void _finish(int statusCode) {
    final ok =
        statusCode >= _firstSuccessStatus && statusCode < _firstRedirectStatus;
    lastMessage = ok
        ? AppStrings.sslPinnedOk(statusCode)
        : AppStrings.sslServerReturned(statusCode);
    value = ok ? SslPinningStatus.success : SslPinningStatus.warning;
  }

  void _fail(Object error) {
    final cause = error is DioException ? (error.error ?? error) : error;
    lastError = switch (cause) {
      TlsException _ => AppStrings.sslMismatchCause(cause),
      TimeoutException _ ||
      SocketException _ => AppStrings.sslNetworkIssue(cause),
      _ => cause.toString(),
    };
    value = SslPinningStatus.failure;
  }
}
