import 'package:drift/drift.dart';
import '../../core/constants/api_constants.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../local/app_database.dart';

/// Concrete implementation of [BookmarkRepository].
/// Bookmarks are fully local (offline-first by nature).
class BookmarkRepositoryImpl implements BookmarkRepository {
  final AppDatabase _db;

  BookmarkRepositoryImpl({required AppDatabase db}) : _db = db;

  @override
  Future<List<Movie>> getBookmarkedMovies(int userId) async {
    final bookmarks = await _db.getBookmarksForUser(userId);
    final movies = <Movie>[];
    for (final bm in bookmarks) {
      final entry = await _db.getMovieById(bm.movieId);
      if (entry != null) {
        movies.add(
          Movie(
            id: entry.id,
            remoteId: entry.remoteId,
            title: entry.title,
            overview: entry.overview,
            posterPath: entry.posterPath.isNotEmpty
                ? '${ApiConstants.tmdbImageBase}${entry.posterPath}'
                : '',
            backdropPath: entry.backdropPath.isNotEmpty
                ? '${ApiConstants.tmdbImageBase}${entry.backdropPath}'
                : '',
            voteAverage: entry.voteAverage,
            releaseDate: entry.releaseDate,
          ),
        );
      }
    }
    return movies;
  }

  @override
  Future<bool> toggleBookmark({
    required int userId,
    required int movieId,
  }) async {
    final bookmarked = await _db.isBookmarked(userId, movieId);
    if (bookmarked) {
      await _db.removeBookmark(userId, movieId);
      return false;
    } else {
      await _db.addBookmark(
        BookmarkEntriesCompanion(
          userId: Value(userId),
          movieId: Value(movieId),
        ),
      );
      return true;
    }
  }

  @override
  Future<bool> isBookmarked({required int userId, required int movieId}) =>
      _db.isBookmarked(userId, movieId);
}
