import '../entities/movie.dart';
import '../entities/movie_page.dart';

/// Abstract contract for the movie repository.
abstract class MovieRepository {
  /// Fetch paginated TMDB movie results, cache, return domain list.
  Future<MoviePage> fetchMovies({required int page});

  /// Get all cached movies from DB.
  Future<List<Movie>> getCachedMovies();

  /// Get single movie by TMDB id.
  Future<Movie?> getMovieDetail(int remoteId);
}
