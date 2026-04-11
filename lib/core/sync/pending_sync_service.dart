import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../network/connectivity_service.dart';
import '../../domain/repositories/user_repository.dart';

/// Triggers user sync whenever the app regains connectivity.
class PendingSyncService {
  final ConnectivityService _connectivity;
  final UserRepository _userRepository;
  final StreamController<int> _syncCompletedController =
      StreamController<int>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _syncInProgress = false;

  PendingSyncService({
    required ConnectivityService connectivity,
    required UserRepository userRepository,
  }) : _connectivity = connectivity,
       _userRepository = userRepository;

  Stream<int> get onSyncCompleted => _syncCompletedController.stream;

  void start() {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      final hasTransport = results.any(
        (result) => result != ConnectivityResult.none,
      );
      if (hasTransport) {
        unawaited(syncPendingData(waitForConnection: true));
      }
    });

    unawaited(syncPendingData());
  }

  Future<int> syncPendingData({bool waitForConnection = false}) async {
    if (_syncInProgress) return 0;

    _syncInProgress = true;
    try {
      final isConnected = waitForConnection
          ? await _connectivity.waitUntilConnected()
          : await _connectivity.isConnected;
      if (!isConnected) {
        return 0;
      }

      final syncedCount = await _userRepository.syncUnsyncedUsers();
      if (syncedCount > 0 && !_syncCompletedController.isClosed) {
        _syncCompletedController.add(syncedCount);
      }
      return syncedCount;
    } finally {
      _syncInProgress = false;
    }
  }
}
