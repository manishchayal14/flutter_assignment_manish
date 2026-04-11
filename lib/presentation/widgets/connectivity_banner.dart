import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/network_retry_status.dart';
import '../../di/injection.dart';

/// A banner that shows subtle connectivity and retry status.
class ConnectivityBanner extends StatefulWidget {
  final Widget child;
  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  late final StreamSubscription<List<ConnectivityResult>> _sub;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    final connectivity = sl<ConnectivityService>();
    connectivity.isConnected.then((connected) {
      if (mounted) setState(() => _isOffline = !connected);
    });
    _sub = connectivity.onConnectivityChanged.listen((results) {
      final offline = results.every((r) => r == ConnectivityResult.none);
      if (mounted) setState(() => _isOffline = offline);
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NetworkRetryStatus.instance.activeRetries,
      builder: (context, activeRetries, _) {
        final isRetrying = activeRetries > 0;
        final message = _isOffline
            ? 'Reconnecting... You are offline'
            : isRetrying
            ? 'Reconnecting... Retrying failed requests in the background'
            : null;

        return Column(
          children: [
            if (message != null)
              Container(
                width: double.infinity,
                color: _isOffline
                    ? Colors.orange.shade700
                    : Colors.blueGrey.shade700,
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            Expanded(child: widget.child),
          ],
        );
      },
    );
  }
}
