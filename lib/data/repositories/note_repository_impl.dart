import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/local_storage.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final LocalStorageService localStorageInfo;

  NoteRepositoryImpl(this.localStorageInfo);

  @override
  Future<List<Note>> getNotes() async {
    final noteModels = await localStorageInfo.getNotes();
    // Sort by Date Descending (Newest first)
    noteModels.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return noteModels;
  }

  @override
  Future<void> saveNote(Note note) async {
    final currentNotes = await localStorageInfo.getNotes();
    final noteModel = NoteModel.fromEntity(note);
    
    final index = currentNotes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      currentNotes[index] = noteModel;
    } else {
      currentNotes.add(noteModel);
    }
    
    await localStorageInfo.saveNotes(currentNotes);
  }

  @override
  Future<void> deleteNote(String id) async {
    final currentNotes = await localStorageInfo.getNotes();
    currentNotes.removeWhere((n) => n.id == id);
    await localStorageInfo.saveNotes(currentNotes);
  }
}
