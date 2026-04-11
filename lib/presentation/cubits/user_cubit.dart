import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/add_user_result.dart';
import '../../domain/repositories/user_repository.dart';
import 'user_state.dart';

/// Cubit that manages the user list with pagination and add-user flows.
class UserCubit extends Cubit<UserState> {
  final UserRepository _repository;

  UserCubit(this._repository) : super(UserInitial());

  /// Load first page of users.
  Future<void> loadUsers() async {
    emit(UserLoading());
    try {
      final users = await _repository.fetchUsers(page: 1);
      emit(
        UserLoaded(users: users, currentPage: 1, hasReachedEnd: users.isEmpty),
      );
    } catch (e) {
      // Try cache fallback
      try {
        final cached = await _repository.getCachedUsers();
        emit(UserError(message: e.toString(), previousUsers: cached));
      } catch (_) {
        emit(UserError(message: e.toString()));
      }
    }
  }

  /// Load next page (infinite scroll).
  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! UserLoaded ||
        currentState.hasReachedEnd ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final newUsers = await _repository.fetchUsers(page: nextPage);

      // Deduplicate by remote id
      final existingIds = currentState.users.map((u) => u.remoteId).toSet();
      final unique = newUsers
          .where((u) => !existingIds.contains(u.remoteId))
          .toList();

      emit(
        currentState.copyWith(
          users: [...currentState.users, ...unique],
          currentPage: nextPage,
          hasReachedEnd: newUsers.isEmpty,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  /// Add user offline-first.
  Future<AddUserResult?> addUser({
    required String name,
    required String job,
  }) async {
    try {
      return await _repository.addUser(name: name, job: job);
    } catch (e) {
      emit(UserError(message: 'Failed to add user: $e'));
      return null;
    }
  }
}
