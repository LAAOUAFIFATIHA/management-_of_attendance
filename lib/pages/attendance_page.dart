import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/seance_service.dart';
import '../services/etudiant_service.dart';
import '../services/presence_service.dart';
import '../models/presence_model.dart';
import '../models/etudiant_model.dart';
import '../models/seance_model.dart';

class AttendancePage extends ConsumerStatefulWidget {
  final String idSeance;
  const AttendancePage({Key? key, required this.idSeance}) : super(key: key);

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  bool _isLoading = false;
  Map<String, Presence> _localPresences = {};
  bool _initialized = false;
  Seance? _seance;

  Future<void> _loadData() async {
    final seanceService = ref.read(seanceServiceProvider);
    final etudiantService = ref.read(etudiantServiceProvider);
    final presenceService = ref.read(presenceServiceProvider);
    
    // get seance but unfortunately I don't have getSeanceById in seance_service. Let me get it from the fast way: stream or direct.
    // wait I don't have getSeanceById, I can fetch from list or add it if needed. For now I get all prof seances
    final seances = await ref.read(profSeancesStreamProvider.future);
    _seance = seances.firstWhere((s) => s.idSeance == widget.idSeance);

    if (_seance == null) return;

    final etudiants = await etudiantService.getEtudiantsByFiliere(_seance!.idFiliere).first;
    final presences = await presenceService.getPresencesBySeance(widget.idSeance).first;

    // Build the map
    Map<String, Presence> map = {};
    for (var presence in presences) {
      map[presence.idEtudiant] = presence;
    }

    // Add missing ones as default: Absent
    for(var e in etudiants) {
      if(!map.containsKey(e.idEtudiant)) {
        map[e.idEtudiant] = Presence(
          idPresence: '',
          idSeance: widget.idSeance,
          idEtudiant: e.idEtudiant,
          statut: 'Présent', // Par défaut
        );
      }
    }

    setState(() {
      _localPresences = map;
      _initialized = true;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _savePresences() async {
    setState(() => _isLoading = true);
    try {
      final list = _localPresences.values.toList();
      await ref.read(presenceServiceProvider).savePresences(list);
      if(mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Présences enregistrées !')));
      }
    } catch(e) {
      if(mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if(!_initialized && !_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final markedCount = _localPresences.values.where((p) => p.statut != '').length;
    final totalCount = _localPresences.length;

    // Get list of etudiants
    final etudiantsAsync = _seance != null ? ref.watch(etudiantsByFiliereProvider(_seance!.idFiliere)) : const AsyncValue.loading();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiche de Présence'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _savePresences,
          )
        ],
      ),
      body: etudiantsAsync.when(
        data: (etudiants) {
           return Column(
             children: [
               Container(
                 padding: const EdgeInsets.all(16),
                 color: Theme.of(context).primaryColor.withOpacity(0.1),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      Text('Progrès : $markedCount / $totalCount'),
                      const SizedBox(width: 16),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: totalCount == 0 ? 0 : markedCount / totalCount, 
                          minHeight: 10, 
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                   ],
                 )
               ),
               Expanded(
                 child: ListView.builder(
                   itemCount: etudiants.length,
                   itemBuilder: (context, index) {
                     final e = etudiants[index];
                     final presence = _localPresences[e.idEtudiant]!;
                     
                     return Card(
                       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                       child: Padding(
                         padding: const EdgeInsets.all(16.0),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text('${e.nom} ${e.prenom}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                             const SizedBox(height: 12),
                             Wrap(
                               spacing: 8,
                               children: ['Présent', 'Absent', 'Retard', 'Justifié'].map((statut) {
                                 final isSelected = presence.statut == statut;
                                 return ChoiceChip(
                                   label: Text(statut),
                                   selected: isSelected,
                                   onSelected: (selected) {
                                     if(selected) {
                                       setState(() {
                                          _localPresences[e.idEtudiant] = presence.copyWith(statut: statut);
                                       });
                                     }
                                   },
                                   selectedColor: _getColor(statut).withOpacity(0.2),
                                   labelStyle: TextStyle(
                                     color: isSelected ? _getColor(statut) : Colors.black,
                                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                   ),
                                 );
                               }).toList(),
                             ),
                             const SizedBox(height: 8),
                             TextFormField(
                               initialValue: presence.commentaire,
                               decoration: const InputDecoration(
                                 labelText: 'Commentaire (optionnel)',
                                 isDense: true,
                                 border: OutlineInputBorder(),
                               ),
                               onChanged: (val) {
                                 _localPresences[e.idEtudiant] = presence.copyWith(commentaire: val);
                               },
                             )
                           ],
                         ),
                       ),
                     );
                   },
                 ),
               ),
             ],
           );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e,__) => Center(child: Text('Erreur: $e')),
      )
    );
  }

  Color _getColor(String statut) {
    switch(statut) {
      case 'Présent': return Colors.green;
      case 'Absent': return Colors.red;
      case 'Retard': return Colors.orange;
      case 'Justifié': return Colors.blue;
      default: return Colors.grey;
    }
  }
}
