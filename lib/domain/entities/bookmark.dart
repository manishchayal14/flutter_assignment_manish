import 'package:equatable/equatable.dart';

/// Domain entity for a Bookmark (user ↔ movie).
class Bookmark extends Equatable {
  final int id;
  final int userId;
  final int movieId;
  final DateTime createdAt;

  const Bookmark({
    required this.id,
    required this.userId,
    required this.movieId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, movieId, createdAt];
}
