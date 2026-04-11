import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../constants/api_constants.dart';

/// Thin wrapper around [Connectivity] for easy mocking.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    if (results.every((result) => result == ConnectivityResult.none)) {
      return false;
    }
    return _hasInternetAccess();
  }

  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;

  Future<bool> waitUntilConnected({
    Duration timeout = const Duration(seconds: 12),
    Duration retryInterval = const Duration(seconds: 2),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (await isConnected) {
        return true;
      }
      await Future.delayed(retryInterval);
    }
    return await isConnected;
  }

  Future<bool> _hasInternetAccess() async {
    final host = Uri.parse(ApiConstants.reqResBaseUrl).host;
    Socket? socket;
    try {
      socket = await Socket.connect(
        host,
        443,
        timeout: const Duration(seconds: 3),
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      socket?.destroy();
    }
  }
}
