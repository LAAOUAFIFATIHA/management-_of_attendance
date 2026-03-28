import 'dart:convert';

class Presence {
  final String idPresence;
  final String idSeance;
  final String idEtudiant;
  final String statut; // 'Présent', 'Absent', 'Retard', 'Justifié'
  final String? commentaire;

  Presence({
    required this.idPresence,
    required this.idSeance,
    required this.idEtudiant,
    required this.statut,
    this.commentaire,
  });

  Presence copyWith({
    String? idPresence,
    String? idSeance,
    String? idEtudiant,
    String? statut,
    String? commentaire }) {
    return Presence(
      idPresence: idPresence ?? this.idPresence,
      idSeance: idSeance ?? this.idSeance,
      idEtudiant: idEtudiant ?? this.idEtudiant,
      statut: statut ?? this.statut,
      commentaire: commentaire ?? this.commentaire,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_seance': idSeance,
      'id_etudiant': idEtudiant,
      'statut': statut,
      'commentaire': commentaire,
    };
  }

  factory Presence.fromMap(Map<String, dynamic> map, String id) {
    return Presence(
      idPresence: id,
      idSeance: map['id_seance'] ?? '',
      idEtudiant: map['id_etudiant'] ?? '',
      statut: map['statut'] ?? '',
      commentaire: map['commentaire'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Presence.fromJson(String source, String id) =>
      Presence.fromMap(json.decode(source), id);
}
