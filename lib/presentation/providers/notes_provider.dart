import 'package:flutter/foundation.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/note_usecases.dart';

enum NoteFilter { all, pinned, favorites }

class NotesProvider extends ChangeNotifier {
  final GetNotes getNotes;
  final SaveNote saveNote;
  final DeleteNote deleteNote;

  List<Note> _notes = [];

  // Filters
  NoteFilter _filter = NoteFilter.all;
  NoteFilter get filter => _filter;

  void setFilter(NoteFilter newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  // Main notes list (active only: not archived, not deleted)
  List<Note> get notes {
    var baseNotes = _notes.where((n) => !n.isArchived && !n.isDeleted).toList();
    
    List<Note> filtered;
    switch (_filter) {
      case NoteFilter.pinned:
        filtered = baseNotes.where((n) => n.isPinned).toList();
        break;
      case NoteFilter.favorites:
        filtered = baseNotes.where((n) => n.isFavorite).toList();
        break;
      case NoteFilter.all:
      default:
        filtered = baseNotes;
        break;
    }
    
    return _applySearch(filtered);
  }

  // Archived notes list (not deleted)
  List<Note> get archivedNotes {
    var filtered = _notes.where((n) => n.isArchived && !n.isDeleted).toList();
    return _applySearch(filtered);
  }

  // Trash notes list (deleted)
  List<Note> get trashNotes {
    var filtered = _notes.where((n) => n.isDeleted).toList();
    return _applySearch(filtered);
  }

  // Favorite notes list (active only)
  List<Note> get favoriteNotes {
    var filtered = _notes.where((n) => n.isFavorite && !n.isDeleted && !n.isArchived).toList();
    return _applySearch(filtered);
  }

  List<Note> _applySearch(List<Note> source) {
    if (_searchQuery.isEmpty) return source;
    final query = _searchQuery.toLowerCase();
    return source.where((note) {
      return note.title.toLowerCase().contains(query) || 
             note.content.toLowerCase().contains(query);
    }).toList();
  }


  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  
  // DB Status
  String _dbConnectionStatus = 'Checking...'; // "Connected", "Error", "Offline"
  String get dbConnectionStatus => _dbConnectionStatus;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  NotesProvider({
    required this.getNotes,
    required this.saveNote,
    required this.deleteNote,
  });

  Future<void> loadNotes() async {
    try {
      _isLoading = true;
      _dbConnectionStatus = 'Connecting...';
      notifyListeners();
      
      final loadedNotes = await getNotes();
      _notes = List<Note>.from(loadedNotes);
      _sortNotes();
      
      _dbConnectionStatus = 'Connected ✅'; // Success
    } catch (e) {
      debugPrint('Error loading notes: $e');
      _dbConnectionStatus = 'Failed ❌'; // Error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOrUpdateNote(Note note) async {
    await saveNote(note);
    await loadNotes(); // Reload to refresh list and sort
  }

  Future<void> removeNote(String id) async {
    // Default remove is now soft delete (Move to Trash)
    await moveToTrash(id);
  }

  Future<void> togglePin(String id) async {
    final index = _notes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final note = _notes[index];
      final updatedNote = note.copyWith(isPinned: !note.isPinned);
      _notes[index] = updatedNote;
      _sortNotes();
      notifyListeners();
      await saveNote(updatedNote);
    }
  }

  Future<void> toggleArchive(String id) async {
    final index = _notes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final note = _notes[index];
      // When archiving, also unpin to avoid weird state (optional, but cleaner)
      final updatedNote = note.copyWith(
        isArchived: !note.isArchived,
        isPinned: !note.isArchived ? false : note.isPinned, 
      );
      
      _notes[index] = updatedNote;
      // Optimistically remove from current view if we are toggling archive state
      // But actually, since we filter by isArchived, this happens automatically on notifyListeners
      _sortNotes();
      notifyListeners();
      await saveNote(updatedNote);
    }
  }



  void _sortNotes() {
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1; // Pinned first
      }
      return b.createdAt.compareTo(a.createdAt); // Newest first
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
  
  Future<void> toggleFavorite(String id) async {
    final index = _notes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final note = _notes[index];
      final updatedNote = note.copyWith(isFavorite: !note.isFavorite);
      _notes[index] = updatedNote;
      _sortNotes();
      notifyListeners();
      await saveNote(updatedNote);
    }
  }

  Future<void> moveToTrash(String id) async {
    final index = _notes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final note = _notes[index];
      final updatedNote = note.copyWith(
        isDeleted: true,
        isPinned: false, 
        isFavorite: false,
        isArchived: false,
      );
      _notes[index] = updatedNote;
      _sortNotes();
      notifyListeners();
      await saveNote(updatedNote);
    }
  }

  Future<void> restoreFromTrash(String id) async {
    final index = _notes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final note = _notes[index];
      final updatedNote = note.copyWith(isDeleted: false);
      _notes[index] = updatedNote;
      _sortNotes(); 
      notifyListeners();
      await saveNote(updatedNote);
    }
  }

  Future<void> deletePermanently(String id) async {
    _notes.removeWhere((element) => element.id == id);
    notifyListeners();
    await deleteNote(id);
  }
}
