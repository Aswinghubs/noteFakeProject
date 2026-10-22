import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/database/hive_service.dart';
import 'package:flutterproject1/screens/splash_screen.dart';
import 'package:flutterproject1/widgets/sync_listeners.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();
  // final api = ApiService();
  // print(await api.getNotes());
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Offline Notes',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const SyncListener(child: SplashScreen()),
    );
  }
}
