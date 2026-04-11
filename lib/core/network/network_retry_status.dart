import 'package:flutter/foundation.dart';

/// Tracks whether background retries are currently in progress.
class NetworkRetryStatus {
  NetworkRetryStatus._();

  static final NetworkRetryStatus instance = NetworkRetryStatus._();

  final ValueNotifier<int> activeRetries = ValueNotifier<int>(0);
  final Set<Object> _trackedRequests = <Object>{};

  void start(Object token) {
    if (_trackedRequests.add(token)) {
      activeRetries.value++;
    }
  }

  void stop(Object token) {
    if (_trackedRequests.remove(token) && activeRetries.value > 0) {
      activeRetries.value--;
    }
  }
}
