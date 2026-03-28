import 'dart:convert';

class Etudiant {
  final String idEtudiant;
  final String nom;
  final String prenom;
  final String idFiliere;

  Etudiant({
    required this.idEtudiant,
    required this.nom,
    required this.prenom,
    required this.idFiliere,
  });

  Etudiant copyWith({
    String? idEtudiant,
    String? nom,
    String? prenom,
    String? idFiliere,
  }) {
    return Etudiant(
      idEtudiant: idEtudiant ?? this.idEtudiant,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      idFiliere: idFiliere ?? this.idFiliere,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'id_filiere': idFiliere,
    };
  }

  factory Etudiant.fromMap(Map<String, dynamic> map, String id) {
    return Etudiant(
      idEtudiant: id,
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      idFiliere: map['id_filiere'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Etudiant.fromJson(String source, String id) =>
      Etudiant.fromMap(json.decode(source), id);
}
