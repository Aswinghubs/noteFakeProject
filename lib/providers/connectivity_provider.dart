import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/services/connectivity_services.dart';

final connectivityProvider = Provider((ref) => ConnectivityService());
