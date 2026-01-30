import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../../core/services/cipher_service.dart';
import '../datasources/postgres_database.dart';

class NoteRepositoryPostgres implements NoteRepository {
  final PostgresDatabaseService _db;
  final CipherService _cipher;

  NoteRepositoryPostgres(this._db, this._cipher);

  @override
  Future<List<Note>> getNotes() async {
    return await _db.getAllNotes(_cipher.decrypt);
  }

  @override
  Future<void> saveNote(Note note) async {
    await _db.saveNote(note, _cipher.encrypt);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _db.deleteNote(id);
  }
}
