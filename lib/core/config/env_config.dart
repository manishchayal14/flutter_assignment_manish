import 'package:flutter/services.dart';

/// Loads simple key/value environment variables from the bundled `.env` asset.
class EnvConfig {
  EnvConfig._();

  static final Map<String, String> _values = <String, String>{};
  static bool _isLoaded = false;

  static Future<void> load({String assetPath = '.env'}) async {
    if (_isLoaded) return;

    try {
      final raw = await rootBundle.loadString(assetPath);
      _values
        ..clear()
        ..addAll(_parse(raw));
    } catch (_) {
      _values.clear();
    } finally {
      _isLoaded = true;
    }
  }

  static String get(String key, {String fallback = ''}) =>
      _values[key]?.trim() ?? fallback;

  static Map<String, String> _parse(String raw) {
    final values = <String, String>{};

    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

      final separatorIndex = trimmed.indexOf('=');
      if (separatorIndex <= 0) continue;

      final key = trimmed.substring(0, separatorIndex).trim();
      final value = trimmed.substring(separatorIndex + 1).trim();
      values[key] = value;
    }

    return values;
  }
}
