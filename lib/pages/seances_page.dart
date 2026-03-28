import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../services/seance_service.dart';
import '../services/module_service.dart';
import '../services/filiere_service.dart';
import '../models/seance_model.dart';
import '../models/module_model.dart';
import '../models/filiere_model.dart';

class SeancesPage extends ConsumerWidget {
  const SeancesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seancesStream = ref.watch(profSeancesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Séances'),
      ),
      body: seancesStream.when(
        data: (seances) {
          if (seances.isEmpty) {
            return const Center(child: Text('Aucune séance trouvée.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: seances.length,
            itemBuilder: (context, index) {
              final seance = seances[index];
              return _SeanceCard(seance: seance);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/seances/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SeanceCard extends ConsumerWidget {
  final Seance seance;

  const _SeanceCard({required this.seance});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesFuture = ref.watch(modulesStreamProvider);
    final filieresFuture = ref.watch(filieresStreamProvider);

    String moduleName = seance.idModule;
    if (modulesFuture is AsyncData<List<Module>>) {
       final mod = modulesFuture.value.firstWhere((m) => m.idModule == seance.idModule, orElse: () => Module(idModule: '', nomModule: 'Inconnu'));
       moduleName = mod.nomModule;
    }

    String filiereName = seance.idFiliere;
    if (filieresFuture is AsyncData<List<Filiere>>) {
       final fil = filieresFuture.value.firstWhere((f) => f.idFiliere == seance.idFiliere, orElse: () => Filiere(idFiliere: '', nomFiliere: 'Inconnu'));
       filiereName = fil.nomFiliere;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          '$moduleName - $filiereName',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
             children: [
               const Icon(Icons.calendar_today, size: 16),
               const SizedBox(width: 8),
               Text(DateFormat('dd/MM/yyyy').format(seance.dateSeance)),
             ]
            ),
            const SizedBox(height: 4),
            Row(
             children: [
               const Icon(Icons.access_time, size: 16),
               const SizedBox(width: 8),
               Text('${seance.heureDebut} - ${seance.heureFin}'),
             ]
            )
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => context.go('/seances/${seance.idSeance}/attendance'),
        onLongPress: () {
          // Confirm delete
           showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Supprimer la séance ?'),
              content: const Text('Toutes les présences associées seront supprimées.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
                TextButton(
                  onPressed: () {
                    ref.read(seanceServiceProvider).deleteSeance(seance.idSeance);
                    Navigator.pop(ctx);
                  }, 
                  child: const Text('Supprimer', style: TextStyle(color: Colors.red))
                ),
              ],
            )
           );
        },
      ),
    );
  }
}
