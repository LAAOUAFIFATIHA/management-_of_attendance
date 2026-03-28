import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/module_model.dart';

final moduleServiceProvider = Provider<ModuleService>((ref) {
  return ModuleService(FirebaseFirestore.instance);
});

final modulesStreamProvider = StreamProvider<List<Module>>((ref) {
  return ref.watch(moduleServiceProvider).getModules();
});

class ModuleService {
  final FirebaseFirestore _firestore;

  ModuleService(this._firestore);

  Stream<List<Module>> getModules() {
    return _firestore.collection('modules').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Module.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<Module?> getModuleById(String id) async {
    try {
      final doc = await _firestore.collection('modules').doc(id).get();
      if (doc.exists) {
        return Module.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<Module> createModule(String nomModule) async {
    final docRef = await _firestore.collection('modules').add({
      'nom_module': nomModule,
    });
    return Module(idModule: docRef.id, nomModule: nomModule);
  }
}
