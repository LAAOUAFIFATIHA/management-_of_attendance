import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/filiere_model.dart';

final filiereServiceProvider = Provider<FiliereService>((ref) {
  return FiliereService(FirebaseFirestore.instance);
});

final filieresStreamProvider = StreamProvider<List<Filiere>>((ref) {
  return ref.watch(filiereServiceProvider).getFilieres();
});

class FiliereService {
  final FirebaseFirestore _firestore;

  FiliereService(this._firestore);

  Stream<List<Filiere>> getFilieres() {
    return _firestore.collection('filieres').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Filiere.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<Filiere> createFiliere(String nomFiliere) async {
    final docRef = await _firestore.collection('filieres').add({
      'nom_filiere': nomFiliere,
    });
    return Filiere(idFiliere: docRef.id, nomFiliere: nomFiliere);
  }
}

