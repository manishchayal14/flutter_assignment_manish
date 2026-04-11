import 'package:workmanager/workmanager.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/dio_client.dart';
import '../../data/local/app_database.dart';
import '../../data/remote/user_api_service.dart';
import '../../data/repositories/user_repository_impl.dart';

/// Unique task name for WorkManager.
const String syncTaskName = 'com.flutter_assignment.syncUnsyncedUsers';

/// WorkManager callback dispatcher — runs in an isolate.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == syncTaskName || task == Workmanager.iOSBackgroundTask) {
      try {
        final repo = UserRepositoryImpl(
          apiService: UserApiService(DioClient.reqRes()),
          db: AppDatabase.instance,
          connectivity: ConnectivityService(),
        );
        await repo.syncUnsyncedUsers();
      } catch (_) {
        // Return false to retry later.
        return false;
      }
    }
    return true;
  });
}

/// Registers the periodic sync task.
Future<void> initWorkManager() async {
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'syncUsers',
    syncTaskName,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}
