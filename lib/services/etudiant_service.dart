import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/etudiant_model.dart';

final etudiantServiceProvider = Provider<EtudiantService>((ref) {
  return EtudiantService(FirebaseFirestore.instance);
});

final etudiantsByFiliereProvider = StreamProvider.family<List<Etudiant>, String>((ref, filiereId) {
  return ref.watch(etudiantServiceProvider).getEtudiantsByFiliere(filiereId);
});

class EtudiantService {
  final FirebaseFirestore _firestore;

  EtudiantService(this._firestore);

  Stream<List<Etudiant>> getEtudiantsByFiliere(String idFiliere) {
    return _firestore
        .collection('etudiants')
        .where('id_filiere', isEqualTo: idFiliere)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Etudiant.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<int> getTotalEtudiantsByFilieres(List<String> filiereIds) async {
    if (filiereIds.isEmpty) return 0;
    try {
      final querySnapshot = await _firestore
          .collection('etudiants')
          .where('id_filiere', whereIn: filiereIds)
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

   Future<Etudiant?> getEtudiantById(String id) async {
    try {
      final doc = await _firestore.collection('etudiants').doc(id).get();
      if (doc.exists) {
        return Etudiant.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
