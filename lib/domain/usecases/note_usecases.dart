import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetNotes {
  final NoteRepository repository;

  GetNotes(this.repository);

  Future<List<Note>> call() {
    return repository.getNotes();
  }
}

class SaveNote {
  final NoteRepository repository;

  SaveNote(this.repository);

  Future<void> call(Note note) {
    return repository.saveNote(note);
  }
}

class DeleteNote {
  final NoteRepository repository;

  DeleteNote(this.repository);

  Future<void> call(String id) {
    return repository.deleteNote(id);
  }
}
