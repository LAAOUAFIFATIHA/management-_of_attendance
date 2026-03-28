import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/presence_model.dart';

final presenceServiceProvider = Provider<PresenceService>((ref) {
  return PresenceService(FirebaseFirestore.instance);
});

final presencesBySeanceProvider = StreamProvider.family<List<Presence>, String>((ref, seanceId) {
  return ref.watch(presenceServiceProvider).getPresencesBySeance(seanceId);
});

class PresenceService {
  final FirebaseFirestore _firestore;

  PresenceService(this._firestore);

  Stream<List<Presence>> getPresencesBySeance(String idSeance) {
    return _firestore
        .collection('presences')
        .where('id_seance', isEqualTo: idSeance)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Presence.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> savePresences(List<Presence> presences) async {
    final batch = _firestore.batch();
    
    for (var presence in presences) {
      if (presence.idPresence.isEmpty) {
        // Create new
        final docRef = _firestore.collection('presences').doc();
        batch.set(docRef, presence.toMap());
      } else {
        // Update
        final docRef = _firestore.collection('presences').doc(presence.idPresence);
        batch.update(docRef, presence.toMap());
      }
    }

    try {
      await batch.commit();
    } catch (e) {
      throw Exception('Erreur lors de l\'enregistrement des présences: $e');
    }
  }
  
  Future<double> getGlobalAttendanceRate(String idProf) async {
    try {
      // Pour calculer le taux global, on devrait chercher les séances du prof 
      // et pour chaque séance, vérifier le nombre de présents / total
      final seancesSnap = await _firestore.collection('seances').where('id_prof', isEqualTo: idProf).get();
      if(seancesSnap.docs.isEmpty) return 0.0;
      
      int totalPresences = 0;
      int totalEtudiantsAssocies = 0;
      
      for(var doc in seancesSnap.docs) {
        final presencesSnap = await _firestore.collection('presences').where('id_seance', isEqualTo: doc.id).get();
        if(presencesSnap.docs.isNotEmpty) {
           totalEtudiantsAssocies += presencesSnap.docs.length;
           totalPresences += presencesSnap.docs.where((p) => p.data()['statut'] == 'Présent' || p.data()['statut'] == 'Retard').length;
        }
      }
      
      if(totalEtudiantsAssocies == 0) return 0.0;
      return (totalPresences / totalEtudiantsAssocies) * 100;
    } catch(e) {
      return 0.0;
    }
  }

  Future<List<Presence>> getPresencesByEtudiant(String idEtudiant) async {
    try {
      final querySnapshot = await _firestore
          .collection('presences')
          .where('id_etudiant', isEqualTo: idEtudiant)
          .get();
      return querySnapshot.docs.map((doc) => Presence.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      return [];
    }
  }
}
