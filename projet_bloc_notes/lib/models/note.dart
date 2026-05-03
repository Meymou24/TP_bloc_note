class Note {
  final String id;
  String titre;
  String contenu;
  String couleur;
  final DateTime dateCreation;
  DateTime? dateModification;

  Note({
    required this.id,
    required this.titre,
    required this.contenu,
    required this.couleur,
    required this.dateCreation,
    this.dateModification,
  });

  /// Convertit la note en Map JSON pour la persistance
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'couleur': couleur,
      'dateCreation': dateCreation.toIso8601String(),
      'dateModification': dateModification?.toIso8601String(),
    };
  }

  /// Crée une Note depuis un Map JSON (SharedPreferences ou API)
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'].toString(),
      titre: json['titre'] ?? json['title'] ?? '',
      contenu: json['contenu'] ?? json['body'] ?? '',
      couleur: json['couleur'] ?? '#FFE082',
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : DateTime.now(),
      dateModification: json['dateModification'] != null
          ? DateTime.parse(json['dateModification'])
          : null,
    );
  }
}
