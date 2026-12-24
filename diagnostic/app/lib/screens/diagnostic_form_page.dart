import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/catalogue_voyants.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';
import '../models/voyant.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class DiagnosticFormPage extends StatefulWidget {
  final Diagnostic? diagnostic; // null = création, sinon modification
  const DiagnosticFormPage({super.key, this.diagnostic});

  @override
  State<DiagnosticFormPage> createState() => _DiagnosticFormPageState();
}

class _DiagnosticFormPageState extends State<DiagnosticFormPage> {
  final _key = GlobalKey<FormState>();
  final _km = TextEditingController();
  final _desc = TextEditingController();
  Voyant? _voyant;
  String? _photo;
  String _etat = 'actif';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.diagnostic;
    if (d != null) {
      _km.text = '${d.kilometrage}';
      _desc.text = d.description;
      _photo = d.photoPath;
      _etat = d.etat;
      for (final v in catalogue) {
        if (v.nom == d.voyant) _voyant = v;
      }
    }
  }

  @override
  void dispose() {
    _km.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _prendrePhoto(ImageSource source) async {
    try {
      final x = await ImagePicker()
          .pickImage(source: source, maxWidth: 1280, imageQuality: 80);
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(x.path).copy(p.join(
        dir.path,
        'diag_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));
      setState(() => _photo = saved.path);
    } catch (_) {
      // Mode dégradé : permission refusée ou caméra indisponible
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Caméra indisponible : importez une photo ou choisissez le voyant.',
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final v = _voyant!;
    final d = Diagnostic(
      id: widget.diagnostic?.id,
      voyant: v.nom,
      photoPath: _photo,
      description: _desc.text.trim(),
      gravite: v.gravite,
      causeProbable: v.cause,
      conseil: v.conseil,
      date: widget.diagnostic?.date ?? DateTime.now().toIso8601String(),
      kilometrage: int.parse(_km.text),
      etat: _etat,
      // Champs non affichés dans le formulaire : on les conserve
      marque: widget.diagnostic?.marque ?? '',
      modele: widget.diagnostic?.modele ?? '',
      typeProbleme: widget.diagnostic?.typeProbleme ?? '',
      cout: widget.diagnostic?.cout,
      dateReparation: widget.diagnostic?.dateReparation,
    );

    if (widget.diagnostic == null) {
      d.id = await DbHelper.instance.insert(d);
    } else {
      await DbHelper.instance.update(d);
    }

    // Rappel : planifié si actif, annulé si résolu (erreurs ignorées)
    try {
      if (d.etat == 'actif') {
        await ReminderService.instance.schedule(d);
      } else if (d.id != null) {
        await ReminderService.instance.cancel(d.id!);
      }
    } catch (_) {}

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final aPhoto = _photo != null && File(_photo!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.diagnostic == null
            ? 'Nouveau diagnostic'
            : 'Modifier le diagnostic'),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GestureDetector(
              onTap: () => _prendrePhoto(ImageSource.camera),
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white.withValues(alpha: 0.06),
                  border: Border.all(color: Neon.cyan.withValues(alpha: 0.5)),
                  image: aPhoto
                      ? DecorationImage(
                          image: FileImage(File(_photo!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: aPhoto
                    ? null
                    : const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.camera_alt, size: 48, color: Neon.cyan),
                            SizedBox(height: 8),
                            Text('Photographier le voyant'),
                          ],
                        ),
                      ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _prendrePhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Importer depuis la galerie'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Voyant>(
              initialValue: _voyant,
              dropdownColor: Neon.surface,
              decoration: const InputDecoration(labelText: 'Voyant'),
              items: [
                for (final v in catalogue)
                  DropdownMenuItem(value: v, child: Text(v.nom)),
              ],
              onChanged: (v) => setState(() => _voyant = v),
              validator: (v) => v == null ? 'Choisissez un voyant' : null,
            ),
            if (_voyant != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: GlassCard(
                  glow: _voyant!.gravite == 'urgent'
                      ? Neon.pink
                      : (_voyant!.gravite == 'a_surveiller'
                          ? Neon.orange
                          : Neon.green),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _voyant!.signification,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                          'Gravité : ${_voyant!.gravite.replaceAll('_', ' ')}'),
                      Text('Cause probable : ${_voyant!.cause}'),
                      Text('Conseil : ${_voyant!.conseil}'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _km,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kilométrage'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 0 ? 'Entrez un nombre positif' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'actif', label: Text('Actif')),
                ButtonSegment(value: 'resolu', label: Text('Résolu')),
              ],
              selected: {_etat},
              onSelectionChanged: (s) => setState(() => _etat = s.first),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
