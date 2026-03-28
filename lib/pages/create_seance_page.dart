import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../services/seance_service.dart';
import '../services/module_service.dart';
import '../services/filiere_service.dart';
import '../services/auth_service.dart';
import '../models/seance_model.dart';
import '../models/module_model.dart';
import '../models/filiere_model.dart';

class CreateSeancePage extends ConsumerStatefulWidget {
  const CreateSeancePage({Key? key}) : super(key: key);

  @override
  ConsumerState<CreateSeancePage> createState() => _CreateSeancePageState();
}

class _CreateSeancePageState extends ConsumerState<CreateSeancePage> {
  final _formKey = GlobalKey<FormState>();
  
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _heureDebut;
  TimeOfDay? _heureFin;
  String? _selectedModule;
  String? _selectedFiliere;
  bool _isLoading = false;

  Future<void> _pickDate() async {
    final dt = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if(dt != null) {
      setState(() => _selectedDate = dt);
    }
  }

  Future<void> _pickTime(bool isDebut) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if(t != null) {
      setState(() {
        if(isDebut) {
          _heureDebut = t;
        } else {
          _heureFin = t;
        }
      });
    }
  }

  Future<void> _saveSeance() async {
    if(!_formKey.currentState!.validate()) return;
    if(_selectedDate == null || _heureDebut == null || _heureFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir la date et les heures')));
      return;
    }
    
    final prof = ref.read(currentProfesseurProvider).value;
    if(prof == null) return;

    setState(() => _isLoading = true);

    try {
      final seance = Seance(
        idSeance: '',
        dateSeance: _selectedDate!,
        heureDebut: _heureDebut!.format(context),
        heureFin: _heureFin!.format(context),
        idProf: prof.idProf,
        idModule: _selectedModule!,
        idFiliere: _selectedFiliere!,
      );

      await ref.read(seanceServiceProvider).createSeance(seance);
      if(mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Séance créée avec succès')));
      }
    } catch(e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createNewFiliere() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle Filière'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nom de la filière'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) Navigator.pop(ctx, val);
            },
            child: const Text('Créer'),
          ),
        ],
      )
    );
    
    if (name != null && mounted) {
      try {
        setState(() => _isLoading = true);
        final newFiliere = await ref.read(filiereServiceProvider).createFiliere(name);
        setState(() {
          _selectedFiliere = newFiliere.idFiliere;
        });
      } finally {
        if(mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _createNewModule() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau Module'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nom du module'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) Navigator.pop(ctx, val);
            },
            child: const Text('Créer'),
          ),
        ],
      )
    );
    
    if (name != null && mounted) {
      try {
        setState(() => _isLoading = true);
        final newModule = await ref.read(moduleServiceProvider).createModule(name);
        setState(() {
          _selectedModule = newModule.idModule;
        });
      } finally {
        if(mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modulesAsync = ref.watch(modulesStreamProvider);
    final filieresAsync = ref.watch(filieresStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle Séance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              filieresAsync.when(
                data: (filieres) => Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Filière'),
                        value: filieres.any((f) => f.idFiliere == _selectedFiliere) ? _selectedFiliere : null,
                        items: filieres.map((f) => DropdownMenuItem(value: f.idFiliere, child: Text(f.nomFiliere))).toList(),
                        onChanged: (v) => setState(() => _selectedFiliere = v),
                        validator: (v) => v == null ? 'Sélectionnez une filière' : null,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.blue, size: 30),
                      onPressed: _createNewFiliere,
                      tooltip: 'Créer une nouvelle filière',
                    ),
                  ]
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e,__) => Text('Erreur: $e'),
              ),
              const SizedBox(height: 16),
              modulesAsync.when(
                data: (modules) => Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Module'),
                        value: modules.any((m) => m.idModule == _selectedModule) ? _selectedModule : null,
                        items: modules.map((m) => DropdownMenuItem(value: m.idModule, child: Text(m.nomModule))).toList(),
                        onChanged: (v) => setState(() => _selectedModule = v),
                        validator: (v) => v == null ? 'Sélectionnez un module' : null,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.blue, size: 30),
                      onPressed: _createNewModule,
                      tooltip: 'Créer un nouveau module',
                    ),
                  ]
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e,__) => Text('Erreur: $e'),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(_selectedDate == null ? 'Choisir la date' : DateFormat('dd/MM/yyyy').format(_selectedDate!)),
                leading: const Icon(Icons.calendar_today),
                onTap: _pickDate,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12)
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text(_heureDebut == null ? 'Heure début' : _heureDebut!.format(context)),
                      leading: const Icon(Icons.access_time),
                      onTap: () => _pickTime(true),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12)
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ListTile(
                      title: Text(_heureFin == null ? 'Heure fin' : _heureFin!.format(context)),
                      leading: const Icon(Icons.access_time),
                      onTap: () => _pickTime(false),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12)
                      ),
                    ),
                  )
                ]
              ),
              const SizedBox(height: 32),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveSeance,
                    child: const Text('Enregistrer la séance'),
                  ),
                )
            ]
          )
        )
      )
    );
  }
}
