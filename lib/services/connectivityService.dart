import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Function(bool isOnline)? onStatusChanged;

  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();

    return !result.contains(ConnectivityResult.none);
  }

  void startListening() {
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      final online = !result.contains(ConnectivityResult.none);

      if (onStatusChanged != null) {
        onStatusChanged!(online);
      }
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
