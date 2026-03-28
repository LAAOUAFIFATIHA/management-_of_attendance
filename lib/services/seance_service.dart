import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/seance_model.dart';
import 'auth_service.dart';

final seanceServiceProvider = Provider<SeanceService>((ref) {
  return SeanceService(FirebaseFirestore.instance);
});

final profSeancesStreamProvider = StreamProvider<List<Seance>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  
  final profFuture = ref.watch(currentProfesseurProvider);
  return profFuture.when(
    data: (prof) {
      if (prof == null) return const Stream.empty();
      return ref.watch(seanceServiceProvider).getSeancesByProf(prof.idProf);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

class SeanceService {
  final FirebaseFirestore _firestore;

  SeanceService(this._firestore);

  Stream<List<Seance>> getSeancesByProf(String idProf) {
    return _firestore
        .collection('seances')
        .where('id_prof', isEqualTo: idProf)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) => Seance.fromMap(doc.data(), doc.id)).toList();
      // On trie localement pour éviter de forcer la création d'un index Firebase
      list.sort((a, b) => b.dateSeance.compareTo(a.dateSeance));
      return list;
    });
  }

  Future<void> createSeance(Seance seance) async {
    try {
      await _firestore.collection('seances').add(seance.toMap());
    } catch (e) {
      throw Exception('Erreur lors de la création de la séance: $e');
    }
  }

  Future<void> updateSeance(Seance seance) async {
    try {
      await _firestore.collection('seances').doc(seance.idSeance).update(seance.toMap());
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la séance: $e');
    }
  }

  Future<void> deleteSeance(String idSeance) async {
    try {
      await _firestore.collection('seances').doc(idSeance).delete();
      // On suppression, we should also probably delete related presences...
      final presencesSnap = await _firestore.collection('presences').where('id_seance', isEqualTo: idSeance).get();
      final batch = _firestore.batch();
      for(var doc in presencesSnap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la séance: $e');
    }
  }

  Future<int> getTodaySeancesCount(String idProf) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final querySnapshot = await _firestore
          .collection('seances')
          .where('id_prof', isEqualTo: idProf)
          .where('date_seance', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date_seance', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();
      
      return querySnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
}
