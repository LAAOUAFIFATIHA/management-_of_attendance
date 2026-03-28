import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This is a placeholder for the actual reporting feature.
    // It fulfills the UI requirement without implementing complex aggregations yet.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports & Historique'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Répartition des présences', style: Theme.of(context).textTheme.titleLarge),
             const SizedBox(height: 24),
             SizedBox(
               height: 250,
               child: PieChart(
                 PieChartData(
                   sections: [
                     PieChartSectionData(color: Colors.green, value: 60, title: 'Présents\n60%', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                     PieChartSectionData(color: Colors.red, value: 15, title: 'Absents\n15%', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                     PieChartSectionData(color: Colors.orange, value: 10, title: 'Retards\n10%', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                     PieChartSectionData(color: Colors.blue, value: 15, title: 'Justifiés\n15%', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                   ],
                   sectionsSpace: 2,
                   centerSpaceRadius: 40,
                 ),
               ),
             ),
             const SizedBox(height: 32),
             Text('Filtres avancés ou Export (CSV/PDF) - Fonctionnalité en dev', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        )
      )
    );
  }
}
