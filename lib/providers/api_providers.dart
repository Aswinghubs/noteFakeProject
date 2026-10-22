import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_services.dart';

final apiProvider = Provider<ApiService>((ref) {
  return ApiService();
});
