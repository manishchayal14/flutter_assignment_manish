import '../entities/add_user_result.dart';
import '../entities/user.dart';

/// Abstract contract for the user repository.
abstract class UserRepository {
  /// Fetch users page from remote, cache in DB, return domain list.
  Future<List<User>> fetchUsers({required int page});

  /// Get all cached users from DB.
  Future<List<User>> getCachedUsers();

  /// Add a user locally (offline-first). Returns new local id.
  Future<AddUserResult> addUser({required String name, required String job});

  /// Push unsynced users to remote.
  Future<int> syncUnsyncedUsers();
}
