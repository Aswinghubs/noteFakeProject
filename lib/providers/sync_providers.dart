import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/services/sync_services.dart';

import '../repositaries/note_repo.dart';
import '../services/api_services.dart';

final syncProvider = Provider<SyncService>((ref) {
  return SyncService(repository: NoteRepository(), apiService: ApiService());
});
