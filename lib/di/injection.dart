import 'package:get_it/get_it.dart';
import '../core/network/connectivity_service.dart';
import '../core/network/dio_client.dart';
import '../core/sync/pending_sync_service.dart';
import '../data/local/app_database.dart';
import '../data/remote/movie_api_service.dart';
import '../data/remote/user_api_service.dart';
import '../data/repositories/bookmark_repository_impl.dart';
import '../data/repositories/movie_repository_impl.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/repositories/bookmark_repository.dart';
import '../domain/repositories/movie_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../presentation/cubits/bookmark_cubit.dart';
import '../presentation/cubits/movie_cubit.dart';
import '../presentation/cubits/user_cubit.dart';

final sl = GetIt.instance;

/// Registers all dependencies synchronously.
void initDependencies() {
  // ── Core ──
  sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase.instance);
  sl.registerLazySingleton<PendingSyncService>(
    () => PendingSyncService(connectivity: sl(), userRepository: sl()),
  );

  // ── Remote ──
  sl.registerLazySingleton<UserApiService>(
    () => UserApiService(DioClient.reqRes()),
  );
  sl.registerLazySingleton<MovieApiService>(
    () => MovieApiService(DioClient.tmdb()),
  );

  // ── Repositories ──
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(apiService: sl(), db: sl(), connectivity: sl()),
  );
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(apiService: sl(), db: sl(), connectivity: sl()),
  );
  sl.registerLazySingleton<BookmarkRepository>(
    () => BookmarkRepositoryImpl(db: sl()),
  );

  // ── Cubits (factory = new instance per screen) ──
  sl.registerFactory<UserCubit>(() => UserCubit(sl()));
  sl.registerFactory<MovieCubit>(() => MovieCubit(sl()));
  sl.registerFactory<BookmarkCubit>(() => BookmarkCubit(sl()));
}
