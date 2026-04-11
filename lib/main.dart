import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'core/config/env_config.dart';
import 'core/sync/work_manager_sync.dart';
import 'core/sync/pending_sync_service.dart';
import 'di/injection.dart';
import 'presentation/screens/user_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EnvConfig.load();
  initDependencies();
  sl<PendingSyncService>().start();

  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await initWorkManager();
  }

  runApp(const FlutterAssignmentApp());
}

class FlutterAssignmentApp extends StatelessWidget {
  const FlutterAssignmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Assignment',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 2),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const UserListScreen(),
    );
  }
}
