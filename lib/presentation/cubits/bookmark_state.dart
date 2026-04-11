import 'package:equatable/equatable.dart';
import '../../domain/entities/movie.dart';

abstract class BookmarkState extends Equatable {
  const BookmarkState();
  @override
  List<Object?> get props => [];
}

class BookmarkInitial extends BookmarkState {}

class BookmarkLoading extends BookmarkState {}

class BookmarkLoaded extends BookmarkState {
  final List<Movie> bookmarkedMovies;
  const BookmarkLoaded(this.bookmarkedMovies);

  @override
  List<Object?> get props => [bookmarkedMovies];
}

class BookmarkToggled extends BookmarkState {
  final bool isBookmarked;
  const BookmarkToggled(this.isBookmarked);

  @override
  List<Object?> get props => [isBookmarked];
}

class BookmarkError extends BookmarkState {
  final String message;
  const BookmarkError(this.message);

  @override
  List<Object?> get props => [message];
}
