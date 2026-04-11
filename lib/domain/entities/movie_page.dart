import 'package:equatable/equatable.dart';
import 'movie.dart';

/// A paginated page of movie results.
class MoviePage extends Equatable {
  final List<Movie> movies;
  final int totalPages;
  final int totalResults;

  const MoviePage({
    required this.movies,
    required this.totalPages,
    required this.totalResults,
  });

  @override
  List<Object?> get props => [movies, totalPages, totalResults];
}
