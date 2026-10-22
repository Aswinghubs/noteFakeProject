import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/repositaries/note_repo.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';

final noteRepositoryProvider = Provider((ref) {
  return NoteRepository();
});

final noteProvider = StateNotifierProvider<NoteNotifier, List<Note>>((ref) {
  return NoteNotifier(ref.read(noteRepositoryProvider));
});

class NoteNotifier extends StateNotifier<List<Note>> {
  final NoteRepository repository;

  NoteNotifier(this.repository) : super([]) {
    loadNotes();
  }

  void loadNotes() {
    state = repository.getNotes();
  }

  Future<void> addNote({required String title, required String body}) async {
    final note = Note(
      id: const Uuid().v4(),
      title: title,
      body: body,
      updatedAt: DateTime.now(),
      syncStatus: 1,
      version: 1,
    );

    await repository.addNote(note);

    loadNotes();
  }

  Future<void> updateNote(Note note) async {
    note.updatedAt = DateTime.now();
    note.syncStatus = 1;

    await repository.updateNote(note);

    loadNotes();
  }

  Future<void> deleteNote(String id) async {
    await repository.deleteNote(id);

    loadNotes();
  }
}
