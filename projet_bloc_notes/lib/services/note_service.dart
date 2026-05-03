import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import '../models/sort_option.dart';

class NoteService extends ChangeNotifier {
  final SharedPreferences _prefs;
  final List<Note> _notes = [];
  SortOption _currentSort = SortOption.dateRecentFirst;

  static const String _storageKey = 'notes';

  NoteService(this._prefs) {
    _loadNotes();
  }

  List<Note> get notes {
    final sorted = List<Note>.from(_notes);
    _applySorting(sorted);
    return List.unmodifiable(sorted);
  }

  SortOption get currentSort => _currentSort;

  int get count => _notes.length;

  // ─── Tri ────────────────────────────────────────────────────────────────────

  void setSortOption(SortOption option) {
    _currentSort = option;
    notifyListeners();
  }

  void _applySorting(List<Note> list) {
    switch (_currentSort) {
      case SortOption.dateRecentFirst:
        list.sort((a, b) => b.dateCreation.compareTo(a.dateCreation));
        break;
      case SortOption.dateOldFirst:
        list.sort((a, b) => a.dateCreation.compareTo(b.dateCreation));
        break;
      case SortOption.titleAZ:
        list.sort((a, b) => a.titre.toLowerCase().compareTo(b.titre.toLowerCase()));
        break;
      case SortOption.titleZA:
        list.sort((a, b) => b.titre.toLowerCase().compareTo(a.titre.toLowerCase()));
        break;
    }
  }

  // ─── CRUD ───────────────────────────────────────────────────────────────────

  Future<void> addNote(Note note) async {
    _notes.add(note);
    notifyListeners();
    await _saveNotes(); // ✅ await garantit l'écriture sur disque
  }

  Future<void> updateNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      notifyListeners();
      await _saveNotes(); // ✅
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
    await _saveNotes(); // ✅
  }

  Note? getNoteById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Note> search(String query) {
    if (query.trim().isEmpty) return notes;
    final q = query.toLowerCase();
    final filtered = _notes
        .where((n) =>
            n.titre.toLowerCase().contains(q) ||
            n.contenu.toLowerCase().contains(q))
        .toList();
    _applySorting(filtered);
    return filtered;
  }

  // ─── Persistance SharedPreferences ─────────────────────────────────────────

  /// Charge les notes depuis SharedPreferences au démarrage.
  /// Appelle reload() pour s'assurer que les données sont à jour depuis le disque.
  void _loadNotes() {
    final jsonList = _prefs.getStringList(_storageKey) ?? [];
    _notes.clear();
    for (final jsonString in jsonList) {
      try {
        final map = jsonDecode(jsonString) as Map<String, dynamic>;
        _notes.add(Note.fromJson(map));
      } catch (e) {
        // Ignorer les entrées corrompues
        debugPrint('Erreur chargement note: $e');
      }
    }
    notifyListeners();
  }

  /// Sauvegarde toutes les notes dans SharedPreferences.
  /// ⚠️ Utiliser await pour garantir l'écriture effective sur le disque.
  Future<void> _saveNotes() async {
    final jsonList = _notes
        .map((note) => jsonEncode(note.toJson()))
        .toList();
    final succes = await _prefs.setStringList(_storageKey, jsonList);
    if (!succes) {
      debugPrint('⚠️ Erreur: la sauvegarde dans SharedPreferences a échoué');
    }
  }
}
