import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/api_constants.dart';
import '../../domain/repositories/movie_repository.dart';
import 'movie_state.dart';

/// Cubit for movie list + detail.
class MovieCubit extends Cubit<MovieState> {
  final MovieRepository _repository;

  MovieCubit(this._repository) : super(MovieInitial());

  Future<void> loadMovies() async {
    emit(MovieLoading());
    try {
      final result = await _repository.fetchMovies(page: 1);
      emit(
        MovieLoaded(
          movies: result.movies,
          currentPage: 1,
          hasReachedEnd: _hasReachedEnd(
            loadedCount: result.movies.length,
            currentPage: 1,
            totalPages: result.totalPages,
            totalResults: result.totalResults,
          ),
        ),
      );
    } catch (e) {
      try {
        final cached = await _repository.getCachedMovies();
        emit(MovieError(message: e.toString(), previousMovies: cached));
      } catch (_) {
        emit(MovieError(message: e.toString()));
      }
    }
  }

  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! MovieLoaded ||
        currentState.hasReachedEnd ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      if (nextPage > ApiConstants.tmdbMaxPage) {
        emit(currentState.copyWith(hasReachedEnd: true, isLoadingMore: false));
        return;
      }

      final result = await _repository.fetchMovies(page: nextPage);
      final newMovies = result.movies;

      final existingIds = currentState.movies.map((m) => m.remoteId).toSet();
      final unique = newMovies
          .where((m) => !existingIds.contains(m.remoteId))
          .toList();

      final mergedMovies = [...currentState.movies, ...unique];

      emit(
        currentState.copyWith(
          movies: mergedMovies,
          currentPage: nextPage,
          hasReachedEnd: _hasReachedEnd(
            loadedCount: mergedMovies.length,
            currentPage: nextPage,
            totalPages: result.totalPages,
            totalResults: result.totalResults,
          ),
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  Future<void> loadMovieDetail(int remoteId) async {
    emit(MovieLoading());
    try {
      final movie = await _repository.getMovieDetail(remoteId);
      if (movie != null) {
        emit(MovieDetailLoaded(movie));
      } else {
        emit(const MovieError(message: 'Movie not found'));
      }
    } catch (e) {
      emit(MovieError(message: e.toString()));
    }
  }

  bool _hasReachedEnd({
    required int loadedCount,
    required int currentPage,
    required int totalPages,
    required int totalResults,
  }) {
    if (loadedCount == 0) return true;
    if (totalPages > 0 && currentPage >= totalPages) return true;
    if (currentPage >= ApiConstants.tmdbMaxPage) return true;
    if (totalResults <= 0) return false;
    return loadedCount >= totalResults;
  }
}
