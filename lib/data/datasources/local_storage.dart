import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class LocalStorageService {
  static const String _notesKey = 'notes_data';

  Future<List<NoteModel>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString(_notesKey);
    if (notesJson == null) return [];

    final List<dynamic> decodedList = json.decode(notesJson);
    return decodedList.map((e) => NoteModel.fromJson(e)).toList();
  }

  Future<void> saveNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = json.encode(notes.map((e) => e.toJson()).toList());
    await prefs.setString(_notesKey, encodedList);
  }
}
