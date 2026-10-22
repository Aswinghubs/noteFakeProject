import 'package:flutterproject1/database/hive_service.dart';

import '../models/note.dart';

class NoteRepository {
  final box = HiveService.noteBox;

  List<Note> getNotes() {
    return box.values.where((note) => !note.isDeleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> addNote(Note note) async {
    await box.put(note.id, note);
  }

  Future<void> saveOrUpdate(Note note) async {
    await box.put(note.id, note);
  }

  List<Note> getAllNotes() {
    return box.values.toList();
  }

  Future<void> markSynced(String id) async {
    final note = box.get(id);

    if (note == null) return;

    note.syncStatus = 0;
    await note.save();
  }

  Future<void> markConflict(String id) async {
    final note = box.get(id);

    if (note == null) return;

    note.syncStatus = 2;
    await note.save();
  }

  Future<void> remove(String id) async {
    await box.delete(id);
  }

  Future<void> updateNote(Note note) async {
    await box.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    final note = box.get(id);

    if (note != null) {
      note.isDeleted = true;
      note.updatedAt = DateTime.now();
      note.syncStatus = 1;

      await note.save();
    }
  }

  List<Note> getPendingNotes() {
    return box.values.where((note) => note.syncStatus == 1).toList();
  }

  Note? getNote(String id) {
    return box.get(id);
  }

  Future<void> saveNote(Note note) async {
    await box.put(note.id, note);
  }

  Future<void> markAsSynced(Note note) async {
    note.syncStatus = 0;
    await note.save();
  }

  Future<void> markAsConflict(Note note) async {
    note.syncStatus = 2;
    await note.save();
  }
}
