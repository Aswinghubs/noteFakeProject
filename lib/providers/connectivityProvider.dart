import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/services/connectivityService.dart';

final connectivityProvider = Provider((ref) => ConnectivityService());
