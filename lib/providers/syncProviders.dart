import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/services/syncServices.dart';

import '../repositaries/noteRepo.dart';
import '../services/apiServices.dart';

final syncProvider = Provider<SyncService>((ref) {
  return SyncService(repository: NoteRepository(), apiService: ApiService());
});
