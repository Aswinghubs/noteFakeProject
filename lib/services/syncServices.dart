import '../models/note.dart';
import '../repositaries/noteRepo.dart';
import 'apiServices.dart';

class SyncService {
  final NoteRepository repository;
  final ApiService apiService;

  SyncService({required this.repository, required this.apiService});

  Future<void> sync() async {
    print("========== SYNC STARTED ==========");

    // STEP 1: Upload Pending Notes
    final pendingNotes = repository.getPendingNotes();

    for (final note in pendingNotes) {
      final exists = await apiService.noteExists(note.id);

      if (exists) {
        await apiService.updateNote(note);
      } else {
        await apiService.createNote(note);
      }

      note.syncStatus = 0;
      await note.save();

      print("${note.title} uploaded");
    }

    final serverNotes = await apiService.getNotes();

    for (final serverNote in serverNotes) {
      final localNote = repository.getNote(serverNote.id);

      if (localNote == null) {
        await repository.addNote(serverNote);

        print("${serverNote.title} downloaded");
      }
    }
    print("========== SYNC COMPLETED ==========");
  }
}
