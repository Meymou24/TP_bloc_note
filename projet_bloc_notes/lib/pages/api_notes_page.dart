import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/api_service.dart';

class ApiNotesPage extends StatefulWidget {
  const ApiNotesPage({super.key});

  @override
  State<ApiNotesPage> createState() => _ApiNotesPageState();
}

class _ApiNotesPageState extends State<ApiNotesPage> {
  final ApiService _apiService = ApiService();

  // ─── États de la page ────────────────────────────────────────────────────────
  List<Note> _notes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerNotes();
  }

  // ─── Chargement GET ──────────────────────────────────────────────────────────

  Future<void> _chargerNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final notes = await _apiService.getAllNotes();
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // ─── Création POST ───────────────────────────────────────────────────────────

  Future<void> _creerNote() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _DialogCreationNote(),
    );

    if (result == null || !mounted) return;

    setState(() => _isLoading = true);

    final note = await _apiService.createNote(result['titre']!, result['contenu']!);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (note != null) {
      // JSONPlaceholder retourne toujours id=101 pour les POST
      // On l'affiche en tête de liste avec l'id simulé
      setState(() {
        _notes.insert(0, note);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('Note "${note.titre}" créée avec succès !')),
            ],
          ),
          backgroundColor: Colors.green[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Échec de la création de la note'),
            ],
          ),
          backgroundColor: Colors.red[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ─── Suppression DELETE ──────────────────────────────────────────────────────

  Future<bool> _supprimerNote(Note note) async {
    final id = int.tryParse(note.id) ?? 0;
    final succes = await _apiService.deleteNote(id);

    if (!mounted) return false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              succes ? Icons.delete_outline : Icons.error_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                succes
                    ? 'Note supprimée'
                    : 'Erreur lors de la suppression',
              ),
            ),
          ],
        ),
        backgroundColor: succes ? Colors.orange[700] : Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    return succes;
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple[400],
        foregroundColor: Colors.white,
        title: const Text('Notes API'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerNotes,
            tooltip: 'Rafraîchir',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _creerNote,
            tooltip: 'Créer une note',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // État chargement
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Chargement depuis le serveur...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // État erreur
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 72, color: Colors.red[300]),
              const SizedBox(height: 16),
              const Text(
                'Erreur de connexion',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _chargerNotes,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple[400],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // État liste vide
    if (_notes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_outlined, size: 72, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucune note sur le serveur',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // État liste
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _notes.length,
      itemBuilder: (context, index) {
        final note = _notes[index];
        return Dismissible(
          key: Key(note.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.red[400],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white, size: 28),
          ),
          confirmDismiss: (direction) async {
            return await _supprimerNote(note);
          },
          onDismissed: (direction) {
            setState(() {
              _notes.removeAt(index);
            });
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: Colors.deepPurple[300]!, width: 5),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.titre,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#${note.id}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.deepPurple[300],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    note.contenu.length > 80
                        ? '${note.contenu.substring(0, 80)}...'
                        : note.contenu,
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.cloud_done, size: 14, color: Colors.green[400]),
                      const SizedBox(width: 4),
                      Text(
                        'Synchronisé',
                        style: TextStyle(fontSize: 11, color: Colors.green[400]),
                      ),
                      const Spacer(),
                      Text(
                        'Glisser ← pour supprimer',
                        style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Dialogue de création ────────────────────────────────────────────────────

class _DialogCreationNote extends StatefulWidget {
  @override
  State<_DialogCreationNote> createState() => _DialogCreationNoteState();
}

class _DialogCreationNoteState extends State<_DialogCreationNote> {
  final _titreController = TextEditingController();
  final _contenuController = TextEditingController();

  @override
  void dispose() {
    _titreController.dispose();
    _contenuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouvelle note API'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titreController,
            decoration: const InputDecoration(
              labelText: 'Titre',
              prefixIcon: Icon(Icons.title),
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contenuController,
            decoration: const InputDecoration(
              labelText: 'Contenu',
              prefixIcon: Icon(Icons.notes),
              border: OutlineInputBorder(),
            ),
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            if (_titreController.text.trim().isEmpty) return;
            Navigator.pop(context, {
              'titre': _titreController.text.trim(),
              'contenu': _contenuController.text.trim(),
            });
          },
          icon: const Icon(Icons.cloud_upload),
          label: const Text('Envoyer'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple[400],
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
