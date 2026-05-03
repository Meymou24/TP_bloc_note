import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // ─── GET /posts ─────────────────────────────────────────────────────────────

  /// Récupère toutes les notes depuis l'API (limité aux 20 premiers posts)
  Future<List<Note>> getAllNotes() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/posts?_limit=20'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => Note.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Impossible de charger les notes : $e');
    }
  }

  // ─── POST /posts ─────────────────────────────────────────────────────────────

  /// Crée une nouvelle note via l'API
  Future<Note?> createNote(String titre, String contenu) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/posts'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': titre,
              'body': contenu,
              'userId': 1,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Note.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ─── DELETE /posts/{id} ──────────────────────────────────────────────────────

  /// Supprime une note via l'API — retourne true si succès
  Future<bool> deleteNote(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/posts/$id'))
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
