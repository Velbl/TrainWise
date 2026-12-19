import 'package:intl/intl.dart';

/// Number as a person writes it: "82.5", "80", in Serbian "82,5".
String formatNumber(num value, String language, {int decimals = 2}) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return language == 'sr' ? text.replaceAll('.', ',') : text;
}

/// Whole number with grouping, e.g. volume "4,794".
String formatWhole(num value, String language) =>
    NumberFormat('#,##0', language == 'sr' ? 'de' : 'en').format(value);

/// Parses a typed number with a comma or a dot; null when it isn't one.
double? parseNumber(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}

String formatSeconds(int seconds) => seconds < 60
    ? '$seconds s'
    : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Lower case without diacritics, so "cucanj" finds "Čučanj".
String searchKey(String text) {
  const plain = {'č': 'c', 'ć': 'c', 'š': 's', 'ž': 'z', 'đ': 'dj'};
  return text
      .toLowerCase()
      .split('')
      .map((c) => plain[c] ?? c)
      .join()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}

/// Whether every typed word starts a word of [text].
bool matchesSearch(String text, String query) {
  final words = searchKey(text).split(' ');
  return searchKey(query)
      .split(' ')
      .every((q) => words.any((w) => w.startsWith(q)));
}

/// Applies one numpad key ('0'-'9', '.', 'back') to a typed number, which
/// always uses a dot. Keys that would break the limits are ignored.
String applyNumpadKey(String buffer, String key, {required bool decimals}) {
  if (key == 'back') {
    return buffer.isEmpty ? buffer : buffer.substring(0, buffer.length - 1);
  }
  final dot = buffer.indexOf('.');
  if (key == '.') {
    if (!decimals || dot >= 0) return buffer;
    return buffer.isEmpty ? '0.' : '$buffer.';
  }
  if (dot >= 0) return buffer.length - dot > 2 ? buffer : '$buffer$key';
  if (buffer == '0') return key;
  return buffer.length >= 4 ? buffer : '$buffer$key';
}
