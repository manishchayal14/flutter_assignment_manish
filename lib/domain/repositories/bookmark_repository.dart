import '../entities/movie.dart';

/// Abstract contract for the bookmark repository.
abstract class BookmarkRepository {
  /// Get all bookmarked movies for a user.
  Future<List<Movie>> getBookmarkedMovies(int userId);

  /// Toggle bookmark (add / remove). Returns true if now bookmarked.
  Future<bool> toggleBookmark({required int userId, required int movieId});

  /// Check if a movie is bookmarked by user.
  Future<bool> isBookmarked({required int userId, required int movieId});
}
