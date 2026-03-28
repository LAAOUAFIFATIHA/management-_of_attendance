import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class Seance {
  final String idSeance;
  final DateTime dateSeance;
  final String heureDebut;
  final String heureFin;
  final String idProf;
  final String idModule;
  final String idFiliere;

  Seance({
    required this.idSeance,
    required this.dateSeance,
    required this.heureDebut,
    required this.heureFin,
    required this.idProf,
    required this.idModule,
    required this.idFiliere,
  });

  Seance copyWith({
    String? idSeance,
    DateTime? dateSeance,
    String? heureDebut,
    String? heureFin,
    String? idProf,
    String? idModule,
    String? idFiliere,
  }) {
    return Seance(
      idSeance: idSeance ?? this.idSeance,
      dateSeance: dateSeance ?? this.dateSeance,
      heureDebut: heureDebut ?? this.heureDebut,
      heureFin: heureFin ?? this.heureFin,
      idProf: idProf ?? this.idProf,
      idModule: idModule ?? this.idModule,
      idFiliere: idFiliere ?? this.idFiliere,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date_seance': Timestamp.fromDate(dateSeance),
      'heure_debut': heureDebut,
      'heure_fin': heureFin,
      'id_prof': idProf,
      'id_module': idModule,
      'id_filiere': idFiliere,
    };
  }

  factory Seance.fromMap(Map<String, dynamic> map, String id) {
    return Seance(
      idSeance: id,
      dateSeance: (map['date_seance'] as Timestamp).toDate(),
      heureDebut: map['heure_debut'] ?? '',
      heureFin: map['heure_fin'] ?? '',
      idProf: map['id_prof'] ?? '',
      idModule: map['id_module'] ?? '',
      idFiliere: map['id_filiere'] ?? '',
    );
  }
}
