import 'dart:convert';

class Filiere {
  final String idFiliere;
  final String nomFiliere;

  Filiere({
    required this.idFiliere,
    required this.nomFiliere,
  });

  Filiere copyWith({
    String? idFiliere,
    String? nomFiliere,
  }) {
    return Filiere(
      idFiliere: idFiliere ?? this.idFiliere,
      nomFiliere: nomFiliere ?? this.nomFiliere,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom_filiere': nomFiliere,
    };
  }

  factory Filiere.fromMap(Map<String, dynamic> map, String id) {
    return Filiere(
      idFiliere: id,
      nomFiliere: map['nom_filiere'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Filiere.fromJson(String source, String id) =>
      Filiere.fromMap(json.decode(source), id);
}
