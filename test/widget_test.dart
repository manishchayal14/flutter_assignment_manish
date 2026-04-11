import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_assignment/core/network/connectivity_service.dart';
import 'package:flutter_assignment/core/sync/pending_sync_service.dart';
import 'package:flutter_assignment/di/injection.dart';
import 'package:flutter_assignment/domain/entities/add_user_result.dart';
import 'package:flutter_assignment/domain/entities/user.dart';
import 'package:flutter_assignment/domain/repositories/user_repository.dart';
import 'package:flutter_assignment/presentation/cubits/user_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assignment/main.dart';

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerLazySingleton<ConnectivityService>(
      () => _FakeConnectivityService(),
    );
    sl.registerLazySingleton<UserRepository>(() => _FakeUserRepository());
    sl.registerLazySingleton<PendingSyncService>(
      () => PendingSyncService(connectivity: sl(), userRepository: sl()),
    );
    sl.registerFactory(() => UserCubit(sl<UserRepository>()));
  });

  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const FlutterAssignmentApp());
    await tester.pump();

    // The User list screen should display the "Users" title.
    expect(find.text('Users'), findsOneWidget);
  });
}

class _FakeConnectivityService extends ConnectivityService {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      Stream.value(const [ConnectivityResult.wifi]);

  @override
  Future<bool> waitUntilConnected({
    Duration timeout = const Duration(seconds: 12),
    Duration retryInterval = const Duration(seconds: 2),
  }) async => true;
}

class _FakeUserRepository implements UserRepository {
  @override
  Future<AddUserResult> addUser({
    required String name,
    required String job,
  }) async => const AddUserResult(userId: 1, isSynced: true);

  @override
  Future<List<User>> fetchUsers({required int page}) async => const <User>[];

  @override
  Future<List<User>> getCachedUsers() async => const <User>[];

  @override
  Future<int> syncUnsyncedUsers() async => 0;
}
