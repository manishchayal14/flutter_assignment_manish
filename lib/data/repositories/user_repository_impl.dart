import 'package:drift/drift.dart';
import '../../core/network/connectivity_service.dart';
import '../../domain/entities/add_user_result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../local/app_database.dart';
import '../models/user_dto.dart';
import '../remote/user_api_service.dart';

/// Concrete implementation of [UserRepository].
///
/// Strategy: **offline-first**.
/// - `fetchUsers` tries network → caches → returns from DB.
/// - If offline, falls back to the local cache.
/// - `addUser` always writes locally first (isSynced=false), then tries remote.
class UserRepositoryImpl implements UserRepository {
  final UserApiService _apiService;
  final AppDatabase _db;
  final ConnectivityService _connectivity;

  UserRepositoryImpl({
    required UserApiService apiService,
    required AppDatabase db,
    required ConnectivityService connectivity,
  }) : _apiService = apiService,
       _db = db,
       _connectivity = connectivity;

  @override
  Future<List<User>> fetchUsers({required int page}) async {
    final online = await _connectivity.isConnected;
    if (online) {
      try {
        final dtos = await _apiService.fetchUsers(page: page);

        for (final dto in dtos) {
          await _db.upsertRemoteUser(
            UserEntriesCompanion(
              remoteId: Value(dto.id),
              email: Value(dto.email),
              firstName: Value(dto.firstName),
              lastName: Value(dto.lastName),
              job: const Value(''),
              avatar: Value(dto.avatar),
              isSynced: const Value(true),
            ),
          );
        }

        final remoteUsers = await _mapRemoteDtosToUsers(dtos);
        if (page == 1) {
          final createdUsers = await _db.getAppCreatedUsers();
          return [..._mapEntriesToUsers(createdUsers), ...remoteUsers];
        }
        return remoteUsers;
      } catch (_) {
        if (page == 1) {
          return getCachedUsers();
        }
        return [];
      }
    }

    if (page == 1) {
      return getCachedUsers();
    }
    return [];
  }

  @override
  Future<List<User>> getCachedUsers() async {
    return _mapEntriesToUsers(await _db.getAllUsers());
  }

  @override
  Future<AddUserResult> addUser({
    required String name,
    required String job,
  }) async {
    final (firstName, lastName) = _splitName(name);

    // 1. Save locally first
    final localId = await _db.insertUser(
      UserEntriesCompanion(
        email: const Value(''),
        firstName: Value(firstName),
        lastName: Value(lastName),
        job: Value(job),
        isSynced: const Value(false),
      ),
    );

    // 2. Attempt remote push
    var isSynced = false;
    final online = await _connectivity.isConnected;
    if (online) {
      try {
        final response = await _apiService.createUser(name: name, job: job);
        final remoteId = int.tryParse(response['id'].toString()) ?? 0;
        await _db.markUserSynced(localId, remoteId);
        isSynced = true;
      } catch (_) {
        // Will be synced later via WorkManager.
      }
    }
    return AddUserResult(userId: localId, isSynced: isSynced);
  }

  @override
  Future<int> syncUnsyncedUsers() async {
    if (!await _connectivity.isConnected) {
      return 0;
    }

    final unsynced = await _db.getUnsyncedUsers();
    var syncedCount = 0;
    for (final entry in unsynced) {
      try {
        final response = await _apiService.createUser(
          name: [
            entry.firstName,
            entry.lastName,
          ].where((part) => part.trim().isNotEmpty).join(' '),
          job: entry.job,
        );
        final remoteId = int.tryParse(response['id'].toString()) ?? 0;
        await _db.markUserSynced(entry.id, remoteId);
        syncedCount++;
      } catch (_) {
        // Retry on next WorkManager run.
      }
    }
    return syncedCount;
  }

  List<User> _mapEntriesToUsers(List<UserEntry> entries) {
    return entries
        .map(
          (e) => User(
            id: e.id,
            remoteId: e.remoteId,
            email: e.email,
            firstName: e.firstName,
            lastName: e.lastName,
            job: e.job,
            avatar: e.avatar,
            isSynced: e.isSynced,
          ),
        )
        .toList();
  }

  Future<List<User>> _mapRemoteDtosToUsers(List<UserDto> dtos) async {
    final users = <User>[];
    for (final dto in dtos) {
      final entry = await _db.getUserByRemoteId(dto.id);
      if (entry != null) {
        users.add(
          User(
            id: entry.id,
            remoteId: entry.remoteId,
            email: entry.email,
            firstName: entry.firstName,
            lastName: entry.lastName,
            job: entry.job,
            avatar: entry.avatar,
            isSynced: entry.isSynced,
          ),
        );
      }
    }
    return users;
  }

  (String, String) _splitName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ('User', '');
    if (parts.length == 1) return (parts.first, '');
    return (parts.first, parts.skip(1).join(' '));
  }
}
