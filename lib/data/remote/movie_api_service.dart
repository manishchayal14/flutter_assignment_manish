import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/movie_dto.dart';

class MovieSearchResponse {
  final List<MovieDto> movies;
  final int totalPages;
  final int totalResults;

  const MovieSearchResponse({
    required this.movies,
    required this.totalPages,
    required this.totalResults,
  });
}

/// Remote data source for TMDB movie API.
class MovieApiService {
  final Dio _dio;

  MovieApiService(this._dio);

  /// Fetch paginated trending movies.
  Future<MovieSearchResponse> fetchMovies({required int page}) async {
    if (!ApiConstants.hasTmdbApiKey) {
      throw StateError(ApiConstants.missingTmdbApiKeyMessage);
    }
    if (page < 1 || page > ApiConstants.tmdbMaxPage) {
      throw RangeError.range(
        page,
        1,
        ApiConstants.tmdbMaxPage,
        'page',
        'TMDB pages must stay within the documented 1-500 range.',
      );
    }

    final response = await _dio.get(
      '/trending/movie/day',
      queryParameters: {'page': page, 'language': 'en-US'},
    );
    final data = response.data as Map<String, dynamic>;
    final results = (data['results'] as List?) ?? const <dynamic>[];
    return MovieSearchResponse(
      movies: results
          .map((json) => MovieDto.fromJson(json as Map<String, dynamic>))
          .toList(),
      totalPages: (data['total_pages'] as num?)?.toInt() ?? 0,
      totalResults: (data['total_results'] as num?)?.toInt() ?? 0,
    );
  }

  /// Fetch single movie detail by TMDB id.
  Future<MovieDto> fetchMovieDetail(int movieId) async {
    if (!ApiConstants.hasTmdbApiKey) {
      throw StateError(ApiConstants.missingTmdbApiKeyMessage);
    }
    final response = await _dio.get(
      '/movie/$movieId',
      queryParameters: {'language': 'en-US'},
    );
    return MovieDto.fromJson(response.data as Map<String, dynamic>);
  }
}
