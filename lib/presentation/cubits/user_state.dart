import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

/// Base state for the User feature.
abstract class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<User> users;
  final bool hasReachedEnd;
  final bool isLoadingMore;
  final int currentPage;

  const UserLoaded({
    required this.users,
    this.hasReachedEnd = false,
    this.isLoadingMore = false,
    this.currentPage = 1,
  });

  UserLoaded copyWith({
    List<User>? users,
    bool? hasReachedEnd,
    bool? isLoadingMore,
    int? currentPage,
  }) => UserLoaded(
    users: users ?? this.users,
    hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    currentPage: currentPage ?? this.currentPage,
  );

  @override
  List<Object?> get props => [users, hasReachedEnd, isLoadingMore, currentPage];
}

class UserError extends UserState {
  final String message;
  final List<User> previousUsers;

  const UserError({required this.message, this.previousUsers = const []});

  @override
  List<Object?> get props => [message, previousUsers];
}
