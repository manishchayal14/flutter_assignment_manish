import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/bookmark_repository.dart';
import 'bookmark_state.dart';

/// Cubit for bookmark operations (tied to a specific user).
class BookmarkCubit extends Cubit<BookmarkState> {
  final BookmarkRepository _repository;

  BookmarkCubit(this._repository) : super(BookmarkInitial());

  /// Load all bookmarked movies for a user.
  Future<void> loadBookmarks(int userId) async {
    emit(BookmarkLoading());
    try {
      final movies = await _repository.getBookmarkedMovies(userId);
      emit(BookmarkLoaded(movies));
    } catch (e) {
      emit(BookmarkError(e.toString()));
    }
  }

  /// Toggle bookmark for user + movie.
  Future<void> toggleBookmark({
    required int userId,
    required int movieId,
  }) async {
    try {
      final isNowBookmarked = await _repository.toggleBookmark(
        userId: userId,
        movieId: movieId,
      );
      emit(BookmarkToggled(isNowBookmarked));
      // Reload full list
      await loadBookmarks(userId);
    } catch (e) {
      emit(BookmarkError(e.toString()));
    }
  }

  /// Check single bookmark state.
  Future<void> checkBookmark({
    required int userId,
    required int movieId,
  }) async {
    try {
      final bookmarked = await _repository.isBookmarked(
        userId: userId,
        movieId: movieId,
      );
      emit(BookmarkToggled(bookmarked));
    } catch (e) {
      emit(BookmarkError(e.toString()));
    }
  }
}
