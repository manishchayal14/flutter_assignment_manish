import '../../core/constants/api_constants.dart';
import '../../domain/entities/movie.dart';

/// DTO for TMDB movie responses.
class MovieDto {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;

  const MovieDto({
    required this.id,
    required this.title,
    this.overview = '',
    this.posterPath = '',
    this.backdropPath = '',
    this.voteAverage = 0.0,
    this.releaseDate = '',
  });

  factory MovieDto.fromJson(Map<String, dynamic> json) {
    return MovieDto(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? '') as String,
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String? ?? '',
      backdropPath: json['backdrop_path'] as String? ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: json['release_date'] as String? ?? '',
    );
  }

  Movie toEntity({int localId = 0}) => Movie(
    id: localId,
    remoteId: id,
    title: title,
    overview: overview,
    posterPath: posterPath.isNotEmpty
        ? '${ApiConstants.tmdbImageBase}$posterPath'
        : '',
    backdropPath: backdropPath.isNotEmpty
        ? '${ApiConstants.tmdbImageBase}$backdropPath'
        : '',
    voteAverage: voteAverage,
    releaseDate: releaseDate,
  );
}
