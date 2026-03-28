import 'dart:convert';

class Professeur {
  final String idProf;
  final String nom;
  final String prenom;
  final String email;

  Professeur({
    required this.idProf,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  Professeur copyWith({
    String? idProf,
    String? nom,
    String? prenom,
    String? email,
  }) {
    return Professeur(
      idProf: idProf ?? this.idProf,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_prof': idProf,
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  factory Professeur.fromMap(Map<String, dynamic> map, String id) {
    return Professeur(
      idProf: id,
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      email: map['email'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Professeur.fromJson(String source, String id) =>
      Professeur.fromMap(json.decode(source), id);
}
