import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/providers/connectivity_provider.dart';
import 'package:flutterproject1/providers/sync_providers.dart';

class SyncListener extends ConsumerStatefulWidget {
  final Widget child;

  const SyncListener({super.key, required this.child});

  @override
  ConsumerState<SyncListener> createState() => _SyncListenerState();
}

class _SyncListenerState extends ConsumerState<SyncListener> {
  late final dynamic _connectivity;

  @override
  void initState() {
    super.initState();

    _connectivity = ref.read(connectivityProvider);
    final syncService = ref.read(syncProvider);

    _connectivity.onStatusChanged = (bool online) async {
      if (online) {
        debugPrint('Internet Connected');
        await syncService.sync();
      } else {
        debugPrint('Internet Disconnected');
      }
    };

    _connectivity.startListening();
  }

  @override
  void dispose() {
    _connectivity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
