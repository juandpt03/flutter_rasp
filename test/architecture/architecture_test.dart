import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const packageName = 'flutter_rasp';

final class Source {
  Source(this.path, this.text);

  final String path;
  final String text;

  late final List<String> imports = _uris(_import);
  late final List<String> exports = _uris(_export);
  late final bool isPart = _partOf.hasMatch(text);

  List<String> _uris(RegExp pattern) => [
    for (final match in pattern.allMatches(text))
      ?resolve(path, match.group(1) ?? ''),
  ];
}

final _import = RegExp(r'''^\s*import\s+['"]([^'"]+)['"]''', multiLine: true);
final _export = RegExp(r'''^\s*export\s+['"]([^'"]+)['"]''', multiLine: true);
final _partOf = RegExp(r'^\s*part\s+of\b', multiLine: true);

String? resolve(String from, String uri) {
  if (uri.startsWith('package:$packageName/')) {
    return 'lib/${uri.substring('package:$packageName/'.length)}';
  }
  if (uri.contains(':')) return uri;
  final segments = from.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      segments.removeLast();
    } else if (part != '.') {
      segments.add(part);
    }
  }
  return segments.join('/');
}

String folderOf(String path) => path.substring(0, path.lastIndexOf('/'));

String barrelOf(String folder) =>
    '$folder/${folder.substring(folder.lastIndexOf('/') + 1)}.dart';

bool isBlocFolder(String folder) =>
    RegExp(r'^lib/src/presentation/blocs/[a-z0-9_]+$').hasMatch(folder);

bool inLayer(String path, String layer) => path.startsWith('lib/src/$layer/');

const skippedTestFolders = {'support', 'fixtures'};

const flutterTypedPublicApiImports = {
  'lib/src/domain/enums/shared/host_platform.dart':
      'package:flutter/foundation.dart',
  'lib/src/domain/errors/shared/rasp_exception.dart':
      'package:flutter/services.dart',
};

String aggregatorOf(String folder) =>
    folder == 'test' ? 'test/main_test.dart' : '$folder/main_tests.dart';

void main() {
  final dartFiles = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          !file.path
              .replaceAll(r'\', '/')
              .contains('lib/src/core/l10n/generated/'))
        Source(file.path.replaceAll(r'\', '/'), file.readAsStringSync()),
  ];
  final generated = {
    for (final source in dartFiles)
      if (source.path.endsWith('.g.dart')) source.path,
  };
  final sources = [
    for (final source in dartFiles)
      if (!generated.contains(source.path)) source,
  ];
  final byPath = {for (final source in sources) source.path: source};

  List<String> importViolations(
    String layer,
    bool Function(String target) forbidden,
  ) => [
    for (final source in sources)
      if (inLayer(source.path, layer))
        for (final target in [...source.imports, ...source.exports])
          if (forbidden(target)) '${source.path} -> $target',
  ];

  bool anyLayer(String target, List<String> layers) =>
      layers.any((layer) => inLayer(target, layer));

  test('state is always a Bloc, never a Cubit', () {
    final found = [
      for (final source in sources)
        if (RegExp(r'\bextends\s+Cubit<').hasMatch(source.text) ||
            source.path.contains('/cubits/'))
          source.path,
    ];
    expect(found, isEmpty);
  });

  test('layers import only what they may and stay global', () {
    const sdk = [
      'package:flutter/',
      'package:material_ui/',
      'package:cupertino_ui/',
      'package:flutter_bloc/',
      'package:cloud_firestore/',
      'package:firebase_',
      'package:dio/',
      'package:http/',
      'package:hive_ce',
      'package:shared_preferences/',
      'package:go_router/',
      'package:get_it/',
      'dart:ui',
      'dart:io',
    ];
    final found = [
      ...importViolations(
        'domain',
        (target) =>
            sdk.any(target.startsWith) ||
            target.contains('/l10n/') ||
            (inLayer(target, 'core') &&
                !target.startsWith('lib/src/core/constants/regex/')) ||
            anyLayer(target, ['infrastructure', 'presentation', 'app']),
      ).where(
        (violation) => !flutterTypedPublicApiImports.entries.any(
          (allowed) => violation == '${allowed.key} -> ${allowed.value}',
        ),
      ),
      ...importViolations(
        'infrastructure',
        (target) =>
            target.startsWith('package:get_it/') ||
            anyLayer(target, ['presentation', 'app']),
      ),
      ...importViolations(
        'presentation',
        (target) =>
            target.startsWith('package:get_it/') ||
            anyLayer(target, ['infrastructure', 'app']),
      ),
      ...importViolations(
        'core',
        (target) => anyLayer(target, [
          'domain',
          'infrastructure',
          'presentation',
          'app',
        ]),
      ),
      ...importViolations(
        'presentation/design_system',
        (target) =>
            anyLayer(target, ['domain', 'infrastructure', 'app']) ||
            (inLayer(target, 'presentation') &&
                !inLayer(target, 'presentation/design_system')),
      ),
      for (final source in sources)
        if (RegExp(
              'lib/src/(features|shared|design_system|data|presentation/shared'
              '|domain/repositories|core/(domain|data|infrastructure|presentation))/',
            ).hasMatch(source.path) ||
            (folderOf(source.path) == 'lib/src/presentation/widgets/shared' &&
                source.path != barrelOf(folderOf(source.path))) ||
            source.path.startsWith('lib/src/domain/services/') ||
            (source.path.startsWith('lib/src/domain/gateways/') &&
                RegExp(
                  '^(final |base )?class ',
                  multiLine: true,
                ).hasMatch(source.text)))
          source.path,
    ];
    expect(found, isEmpty);
  });

  test('entities own their json: no dto or mapper classes', () {
    final found = [
      for (final source in sources)
        if (source.path.contains('lib/src/infrastructure/models/') ||
            source.path.contains('lib/src/infrastructure/mappers/') ||
            RegExp(r'class\s+\w+(Dto|Mapper)\b').hasMatch(source.text))
          source.path,
    ];
    expect(found, isEmpty);
  });

  test('use cases are one class per entity, never one per operation', () {
    final found = [
      for (final source in sources)
        if (source.path.startsWith('lib/src/domain/use_cases/') &&
            source.path != barrelOf(folderOf(source.path)) &&
            (!source.path.endsWith('_use_cases.dart') ||
                RegExp(r'\bcall\s*\(').hasMatch(source.text)))
          source.path,
    ];
    expect(found, isEmpty);
  });

  test('every folder under lib/src has a complete <folder>.dart barrel', () {
    final folders = <String>{};
    for (final source in sources) {
      if (!source.path.startsWith('lib/src/')) continue;
      var folder = folderOf(source.path);
      while (folder != 'lib/src') {
        folders.add(folder);
        folder = folderOf(folder);
      }
    }
    final found = <String>[];
    for (final folder in folders) {
      if (isBlocFolder(folder)) continue;
      final barrel = byPath[barrelOf(folder)];
      if (barrel == null) {
        found.add('missing ${barrelOf(folder)}');
        continue;
      }
      final expected = {
        for (final source in sources)
          if (folderOf(source.path) == folder &&
              source.path != barrel.path &&
              !source.isPart)
            source.path,
        for (final path in generated)
          if (folderOf(path) == folder) path,
        for (final sub in folders)
          if (folderOf(sub) == folder)
            if (isBlocFolder(sub))
              '$sub/${sub.substring(sub.lastIndexOf('/') + 1)}_bloc.dart'
            else
              barrelOf(sub),
      };
      final actual = barrel.exports.toSet();
      for (final missing in expected.difference(actual)) {
        found.add('${barrel.path}: missing $missing');
      }
      for (final orphan in actual.difference(expected)) {
        found.add('${barrel.path}: unexpected $orphan');
      }
    }
    expect(found, isEmpty);
  });

  test('regular expressions live only in AppRegex', () {
    final literal = RegExp(r'''\bRegExp\s*(\(|\.new\b)|\br['"]''');
    final found = [
      for (final source in sources)
        if (!source.path.startsWith('lib/src/core/constants/regex/'))
          for (final match in literal.allMatches(source.text))
            '${source.path}: ${match.group(0)}',
    ];
    expect(found, isEmpty);
  });

  test('the null assertion operator is never used', () {
    final strings = RegExp(
      r"'''[\s\S]*?'''"
      r'|"""[\s\S]*?"""'
      r"|'(?:[^'\\\n]|\\.)*'"
      r'|"(?:[^"\\\n]|\\.)*"',
    );
    final bang = RegExp(r'(?<!\bis)(?<=[\w)\]])!(?!=)');
    final found = <String>[];
    for (final source in sources) {
      final lines = source.text.replaceAll(strings, "''").split('\n');
      for (var index = 0; index < lines.length; index++) {
        if (bang.hasMatch(lines[index])) {
          found.add('${source.path}:${index + 1}: ${lines[index].trim()}');
        }
      }
    }
    expect(found, isEmpty);
  });

  test('every test file is reached from test/main_test.dart', () {
    final tests = [
      for (final file in Directory('test').listSync(recursive: true))
        if (file is File &&
            (file.path.endsWith('_test.dart') ||
                file.path.endsWith('/main_tests.dart')))
          Source(file.path.replaceAll(r'\', '/'), file.readAsStringSync()),
    ];
    final byPath = {for (final source in tests) source.path: source};
    final found = <String>[];
    for (final source in tests) {
      final folders = folderOf(source.path).split('/');
      if (source.path == 'test/main_test.dart' ||
          (folders.length > 1 && skippedTestFolders.contains(folders[1]))) {
        continue;
      }
      final folder = source.path.endsWith('/main_tests.dart')
          ? folderOf(folderOf(source.path))
          : folderOf(source.path);
      final aggregator = byPath[aggregatorOf(folder)];
      if (aggregator == null || !aggregator.imports.contains(source.path)) {
        found.add('${aggregatorOf(folder)}: missing ${source.path}');
      }
    }
    expect(found, isEmpty);
  });
}
