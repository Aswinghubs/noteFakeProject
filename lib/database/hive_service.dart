import 'package:hive_flutter/hive_flutter.dart';

import '../models/note.dart';

class HiveService {
  static const String boxName = 'notes';

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteAdapter());
    }

    await Hive.openBox<Note>(boxName);
  }

  static Box<Note> get noteBox => Hive.box<Note>(boxName);
}
