import 'package:equatable/equatable.dart';
import '../../domain/entities/movie.dart';

abstract class MovieState extends Equatable {
  const MovieState();
  @override
  List<Object?> get props => [];
}

class MovieInitial extends MovieState {}

class MovieLoading extends MovieState {}

class MovieLoaded extends MovieState {
  final List<Movie> movies;
  final bool hasReachedEnd;
  final bool isLoadingMore;
  final int currentPage;

  const MovieLoaded({
    required this.movies,
    this.hasReachedEnd = false,
    this.isLoadingMore = false,
    this.currentPage = 1,
  });

  MovieLoaded copyWith({
    List<Movie>? movies,
    bool? hasReachedEnd,
    bool? isLoadingMore,
    int? currentPage,
  }) => MovieLoaded(
    movies: movies ?? this.movies,
    hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    currentPage: currentPage ?? this.currentPage,
  );

  @override
  List<Object?> get props => [
    movies,
    hasReachedEnd,
    isLoadingMore,
    currentPage,
  ];
}

class MovieDetailLoaded extends MovieState {
  final Movie movie;
  const MovieDetailLoaded(this.movie);

  @override
  List<Object?> get props => [movie];
}

class MovieError extends MovieState {
  final String message;
  final List<Movie> previousMovies;

  const MovieError({required this.message, this.previousMovies = const []});

  @override
  List<Object?> get props => [message, previousMovies];
}
