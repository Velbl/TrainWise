// Builds the web app and completes its service worker:
//
//   dart run tool/build_web.dart [base href, default /TrainWise/]
//
// Use this and not `flutter build web`, which leaves the app without offline
// start.
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final baseHref = args.isEmpty ? '/TrainWise/' : args.first;
  final out = Directory('build/web');
  if (out.existsSync()) out.deleteSync(recursive: true);

  final build = await Process.start(
    'flutter',
    [
      'build',
      'web',
      '--release',
      '--base-href=$baseHref',
      // CanvasKit from our own site, so it can be cached for offline use.
      '--no-web-resources-cdn',
    ],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await build.exitCode != 0) exit(1);

  // Flutter's own worker only unregisters itself; don't ship it.
  final flutterWorker = File('${out.path}/flutter_service_worker.js');
  if (flutterWorker.existsSync()) flutterWorker.deleteSync();

  final files = completeServiceWorker(out);
  stdout.writeln('Service worker: ${files.length} files for offline use.');
}

/// Writes the file list and a version derived from all contents into sw.js.
List<String> completeServiceWorker(Directory out) {
  final root = out.absolute.path;
  final files = <String>[
    for (final f in out.listSync(recursive: true).whereType<File>())
      f.absolute.path.substring(root.length + 1).replaceAll(r'\', '/'),
  ].where(_neededOffline).toList()..sort();

  // FNV-1a, 64 bits in two halves; only has to change when any file changes.
  var a = 0x811c9dc5, b = 0x01000193;
  void add(List<int> bytes) {
    for (final byte in bytes) {
      a = ((a ^ byte) * 0x01000193) & 0xFFFFFFFF;
      b = ((b ^ byte) * 0x01000197) & 0xFFFFFFFF;
    }
  }

  for (final f in files) {
    add(utf8.encode(f));
    add(File('$root/$f').readAsBytesSync());
  }
  final worker = File('$root/sw.js');
  final source = worker.readAsStringSync();
  add(utf8.encode(source));
  final version =
      a.toRadixString(16).padLeft(8, '0') + b.toRadixString(16).padLeft(8, '0');

  const emptyVersion = "const VERSION = '';";
  const emptyFiles = 'const FILES = [];';
  if (!source.contains(emptyVersion) || !source.contains(emptyFiles)) {
    throw StateError('sw.js has no placeholders to fill in.');
  }
  worker.writeAsStringSync(
    source
        .replaceFirst(emptyVersion, "const VERSION = '$version';")
        .replaceFirst(emptyFiles, 'const FILES = ${jsonEncode(files)};'),
  );
  return files;
}

bool _neededOffline(String path) {
  if (path == 'sw.js' || path.startsWith('.')) return false;
  if (path.endsWith('.symbols') || path.endsWith('.map')) return false;
  // Alternative renderers this build never loads.
  if (path.startsWith('canvaskit/')) {
    return path.startsWith('canvaskit/canvaskit.') ||
        path.startsWith('canvaskit/chromium/');
  }
  return true;
}
