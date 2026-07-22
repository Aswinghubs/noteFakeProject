import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/apiServices.dart';

final apiProvider = Provider<ApiService>((ref) {
  return ApiService();
});
