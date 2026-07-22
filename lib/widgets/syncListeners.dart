import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/providers/connectivityProvider.dart';
import 'package:flutterproject1/providers/syncProviders.dart';

class SyncListener extends ConsumerStatefulWidget {
  final Widget child;

  const SyncListener({super.key, required this.child});

  @override
  ConsumerState<SyncListener> createState() => _SyncListenerState();
}

class _SyncListenerState extends ConsumerState<SyncListener> {
  @override
  void initState() {
    super.initState();

    final connectivity = ref.read(connectivityProvider);
    final syncService = ref.read(syncProvider);

    connectivity.onStatusChanged = (online) async {
      if (online) {
        debugPrint("Internet Connected");

        await syncService.sync();
      } else {
        debugPrint("Internet Disconnected");
      }
    };

    connectivity.startListening();
  }

  @override
  void dispose() {
    ref.read(connectivityProvider).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
