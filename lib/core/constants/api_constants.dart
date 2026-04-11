import '../config/env_config.dart';

/// Centralized API constants.
class ApiConstants {
  ApiConstants._();

  // ── ReqRes ──
  static const String reqResBaseUrl = 'https://reqres.in/api';
  static String get reqResApiKey => EnvConfig.get('REQRES_API_KEY');

  // ── TMDB ──
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static String get tmdbApiKey => EnvConfig.get('TMDB_API_KEY');
  static const String tmdbImageBase = 'https://image.tmdb.org/t/p/w185';
  static const int tmdbMaxPage = 500;

  static bool get hasReqResApiKey => reqResApiKey.trim().isNotEmpty;
  static bool get hasTmdbApiKey => tmdbApiKey.trim().isNotEmpty;

  static String get missingReqResApiKeyMessage =>
      'Set REQRES_API_KEY in .env to fetch and create users.';

  static String get missingTmdbApiKeyMessage =>
      'Set TMDB_API_KEY in .env to load trending movies.';

  // ── Timeouts ──
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
