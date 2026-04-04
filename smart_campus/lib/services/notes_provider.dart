import 'package:flutter/material.dart';
import '../models/note_model.dart';
import 'storage_service.dart';

class NotesProvider extends ChangeNotifier {
  List<NoteModel> _notes = [];
  String _searchQuery = '';

  List<NoteModel> get notes => _filteredNotes;
  String get searchQuery => _searchQuery;

  List<NoteModel> get _filteredNotes {
    if (_searchQuery.isEmpty) return _notes;
    final q = _searchQuery.toLowerCase();
    return _notes.where((n) =>
        n.title.toLowerCase().contains(q) ||
        n.subject.toLowerCase().contains(q) ||
        n.content.toLowerCase().contains(q)).toList();
  }

  NotesProvider() {
    _load();
  }

  void _load() {
    _notes = StorageService.getNotes();
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addNote(NoteModel note) async {
    _notes.insert(0, note);
    await StorageService.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await StorageService.saveNotes(_notes);
    notifyListeners();
  }
}
