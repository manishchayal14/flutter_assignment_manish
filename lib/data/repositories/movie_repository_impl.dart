import 'package:drift/drift.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/constants/api_constants.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/repositories/movie_repository.dart';
import '../local/app_database.dart';
import '../models/movie_dto.dart';
import '../remote/movie_api_service.dart';

/// Concrete implementation of [MovieRepository].
class MovieRepositoryImpl implements MovieRepository {
  final MovieApiService _apiService;
  final AppDatabase _db;
  final ConnectivityService _connectivity;

  MovieRepositoryImpl({
    required MovieApiService apiService,
    required AppDatabase db,
    required ConnectivityService connectivity,
  }) : _apiService = apiService,
       _db = db,
       _connectivity = connectivity;

  @override
  Future<MoviePage> fetchMovies({required int page}) async {
    final online = await _connectivity.isConnected;
    if (online) {
      try {
        final result = await _apiService.fetchMovies(page: page);

        for (final dto in result.movies) {
          await _db.upsertRemoteMovie(
            MovieEntriesCompanion.insert(
              remoteId: dto.id,
              title: dto.title,
              overview: Value(dto.overview),
              posterPath: Value(dto.posterPath),
              backdropPath: Value(dto.backdropPath),
              voteAverage: Value(dto.voteAverage),
              releaseDate: Value(dto.releaseDate),
            ),
          );
        }

        return MoviePage(
          movies: await _mapRemoteDtosToMovies(result.movies),
          totalPages: result.totalPages,
          totalResults: result.totalResults,
        );
      } catch (_) {
        if (page == 1) {
          final cachedMovies = await getCachedMovies();
          return MoviePage(
            movies: cachedMovies,
            totalPages: 1,
            totalResults: cachedMovies.length,
          );
        }
        rethrow;
      }
    }

    if (page == 1) {
      final cachedMovies = await getCachedMovies();
      return MoviePage(
        movies: cachedMovies,
        totalPages: 1,
        totalResults: cachedMovies.length,
      );
    }
    throw StateError('Additional TMDB pages require an active connection.');
  }

  @override
  Future<List<Movie>> getCachedMovies() async {
    return _mapEntries(await _db.getAllMovies());
  }

  @override
  Future<Movie?> getMovieDetail(int remoteId) async {
    final online = await _connectivity.isConnected;
    if (online) {
      try {
        final dto = await _apiService.fetchMovieDetail(remoteId);
        await _db.upsertRemoteMovie(
          MovieEntriesCompanion.insert(
            remoteId: dto.id,
            title: dto.title,
            overview: Value(dto.overview),
            posterPath: Value(dto.posterPath),
            backdropPath: Value(dto.backdropPath),
            voteAverage: Value(dto.voteAverage),
            releaseDate: Value(dto.releaseDate),
          ),
        );
      } catch (_) {}
    }
    final entry = await _db.getMovieByRemoteId(remoteId);
    if (entry == null) return null;
    return _mapEntry(entry);
  }

  List<Movie> _mapEntries(List<MovieEntry> entries) =>
      entries.map(_mapEntry).toList();

  Future<List<Movie>> _mapRemoteDtosToMovies(List<MovieDto> dtos) async {
    final movies = <Movie>[];
    for (final dto in dtos) {
      final entry = await _db.getMovieByRemoteId(dto.id);
      if (entry != null) {
        movies.add(_mapEntry(entry));
      }
    }
    return movies;
  }

  Movie _mapEntry(MovieEntry e) => Movie(
    id: e.id,
    remoteId: e.remoteId,
    title: e.title,
    overview: e.overview,
    posterPath: e.posterPath.isNotEmpty
        ? '${ApiConstants.tmdbImageBase}${e.posterPath}'
        : '',
    backdropPath: e.backdropPath.isNotEmpty
        ? '${ApiConstants.tmdbImageBase}${e.backdropPath}'
        : '',
    voteAverage: e.voteAverage,
    releaseDate: e.releaseDate,
  );
}
