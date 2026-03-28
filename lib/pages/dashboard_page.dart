import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/seance_service.dart';
import '../services/presence_service.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profFuture = ref.watch(currentProfesseurProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
      ),
      body: profFuture.when(
        data: (prof) {
          if (prof == null) return const Center(child: Text('Professeur introuvable'));
          
          return RefreshIndicator(
            onRefresh: () async {
              // ignore
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, Prof. ${prof.nom} ${prof.prenom}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildStatCards(context, ref, prof.idProf),
                  const SizedBox(height: 24),
                  Text(
                    'Aperçu',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  // Future updates: Add recent seances here
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('Bienvenue sur GestAttend. Utilisez le menu bas pour naviguer.'),
                    ),
                  )
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }

  Widget _buildStatCards(BuildContext context, WidgetRef ref, String idProf) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCardWidget(
                title: 'Séances aujourd\'hui',
                icon: Icons.calendar_today,
                color: Colors.blueAccent,
                valueFuture: ref.read(seanceServiceProvider).getTodaySeancesCount(idProf).then((val) => val.toString()),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCardWidget(
                title: 'Taux de présence',
                icon: Icons.pie_chart,
                color: Colors.green,
                valueFuture: ref.read(presenceServiceProvider).getGlobalAttendanceRate(idProf).then((val) => '${val.toStringAsFixed(1)}%'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCardWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Future<String> valueFuture;

  const _StatCardWidget({
    required this.title,
    required this.icon,
    required this.color,
    required this.valueFuture,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 16),
            FutureBuilder<String>(
              future: valueFuture,
              builder: (context, snapshot) {
                if(snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2));
                }
                if(snapshot.hasError) return const Text('--');
                return Text(
                  snapshot.data ?? '0',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
