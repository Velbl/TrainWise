import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/app_version.dart';

import '../tool/build_web.dart';

/// Rules that are easy to break without noticing.
void main() {
  test('app_version.dart matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion\n'));
  });

  test('both languages have the same texts', () {
    Set<String> keys(String code) =>
        (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map)
            .keys
            .cast<String>()
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('sr'), keys('en'));
  });

  test('plural texts use {count}: Flutter prints # as it is', () {
    for (final code in ['en', 'sr']) {
      expect(
        File('lib/l10n/app_$code.arb').readAsStringSync(),
        isNot(contains('#')),
      );
    }
  });

  test('pages and widgets have no hardcoded colors, sizes or radii', () {
    final banned = RegExp(
      r'Color\(0x|(?<!Tw)Colors\.(?!transparent)|fontSize:|'
      r'circular\(\d',
    );
    for (final dir in ['lib/pages', 'lib/widgets']) {
      for (final file in Directory(dir).listSync().whereType<File>()) {
        expect(
          banned.allMatches(file.readAsStringSync()).map((m) => m[0]),
          isEmpty,
          reason: '${file.path}: use the theme and Tw* tokens',
        );
      }
    }
  });

  group('service worker', () {
    late Directory out;
    setUp(() {
      out = Directory.systemTemp.createTempSync('trainwise_web');
      File('web/sw.js').copySync('${out.path}/sw.js');
      Directory('${out.path}/canvaskit/chromium').createSync(recursive: true);
      for (final f in [
        'index.html',
        'main.dart.js',
        'canvaskit/chromium/canvaskit.wasm',
        'canvaskit/skwasm.wasm',
      ]) {
        File('${out.path}/$f').writeAsStringSync(f);
      }
    });
    tearDown(() => out.deleteSync(recursive: true));

    String version() =>
        RegExp("const VERSION = '(.*)';")
            .firstMatch(File('${out.path}/sw.js').readAsStringSync())![1]!;

    test('lists the app files, without itself and unused renderers', () {
      expect(completeServiceWorker(out), [
        'canvaskit/chromium/canvaskit.wasm',
        'index.html',
        'main.dart.js',
      ]);
    });

    test('its version changes with any file and only then', () {
      completeServiceWorker(out);
      final first = version();
      File('web/sw.js').copySync('${out.path}/sw.js');
      completeServiceWorker(out);
      expect(version(), first);
      File('web/sw.js').copySync('${out.path}/sw.js');
      File('${out.path}/main.dart.js').writeAsStringSync('changed');
      completeServiceWorker(out);
      expect(version(), isNot(first));
    });
  });
}
