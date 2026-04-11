import 'package:equatable/equatable.dart';

/// Domain entity for a Movie.
class Movie extends Equatable {
  final int id; // local DB id
  final int remoteId; // TMDB movie id
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;

  const Movie({
    required this.id,
    required this.remoteId,
    required this.title,
    this.overview = '',
    this.posterPath = '',
    this.backdropPath = '',
    this.voteAverage = 0.0,
    this.releaseDate = '',
  });

  @override
  List<Object?> get props => [
    id,
    remoteId,
    title,
    overview,
    posterPath,
    backdropPath,
    voteAverage,
    releaseDate,
  ];
}
