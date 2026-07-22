import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Function(bool online)? onStatusChanged;

  void startListening() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = !results.contains(ConnectivityResult.none);

      if (onStatusChanged != null) {
        onStatusChanged!(online);
      }
    });
  }

  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();

    return !results.contains(ConnectivityResult.none);
  }

  void dispose() {
    _subscription?.cancel();
  }
}
