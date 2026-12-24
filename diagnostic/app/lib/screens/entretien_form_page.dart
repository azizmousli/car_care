import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/db_helper.dart';
import '../models/maintenance.dart';
import '../models/vehicule.dart';
import '../services/maintenance_service.dart';
import '../theme/app_theme.dart';

class EntretienFormPage extends StatefulWidget {
  final Vehicule vehicule;
  final Maintenance? maintenance; // null = création
  final String? typeInitial;

  const EntretienFormPage({
    super.key,
    required this.vehicule,
    this.maintenance,
    this.typeInitial,
  });

  @override
  State<EntretienFormPage> createState() => _EntretienFormPageState();
}

class _EntretienFormPageState extends State<EntretienFormPage> {
  final _key = GlobalKey<FormState>();
  late String _type;
  late DateTime _date;
  late final TextEditingController _km;
  late final TextEditingController _cout;
  late final TextEditingController _garage;
  late final TextEditingController _remarque;
  late final TextEditingController _intKm;
  late final TextEditingController _intMois;
  String? _photo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final m = widget.maintenance;
    _type = m?.type ?? widget.typeInitial ?? 'vidange';
    _date = m != null
        ? (DateTime.tryParse(m.date) ?? DateTime.now())
        : DateTime.now();
    final t = typeParId(_type);
    _km = TextEditingController(
        text: '${m?.kilometrage ?? widget.vehicule.kilometrage}');
    _cout = TextEditingController(text: m?.cout?.toString() ?? '');
    _garage = TextEditingController(text: m?.garage ?? '');
    _remarque = TextEditingController(text: m?.remarque ?? '');
    _intKm = TextEditingController(text: '${m?.intervalleKm ?? t.intervalleKm}');
    _intMois =
        TextEditingController(text: '${m?.intervalleMois ?? t.intervalleMois}');
    _photo = m?.photoFacture;
  }

  @override
  void dispose() {
    for (final c in [_km, _cout, _garage, _remarque, _intKm, _intMois]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _choisirDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Date de l\'intervention',
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _prendrePhoto(ImageSource source) async {
    try {
      final x = await ImagePicker()
          .pickImage(source: source, maxWidth: 1280, imageQuality: 80);
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(x.path).copy(p.join(
        dir.path,
        'facture_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));
      setState(() => _photo = saved.path);
    } catch (_) {
      _snack('Photo indisponible. Vérifiez les autorisations.');
    }
  }

  String? _entierPositif(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return n == null || n < 0 ? 'Entrez un nombre positif' : null;
  }

  String? _entierOptionnel(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    return _entierPositif(v);
  }

  String? _coutValide(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final n = double.tryParse(t.replaceAll(',', '.'));
    return n == null || n < 0 ? 'Montant invalide' : null;
  }

  Future<void> _enregistrer() async {
    if (!_key.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final coutTexte = _cout.text.trim().replaceAll(',', '.');
    final m = Maintenance(
      id: widget.maintenance?.id,
      vehiculeId: widget.vehicule.id!,
      type: _type,
      date: _date.toIso8601String().substring(0, 10),
      kilometrage: int.parse(_km.text.trim()),
      cout: coutTexte.isEmpty ? null : double.parse(coutTexte),
      garage: _garage.text.trim(),
      remarque: _remarque.text.trim(),
      photoFacture: _photo,
      diagnosticId: widget.maintenance?.diagnosticId,
      intervalleKm: int.tryParse(_intKm.text.trim()) ?? 0,
      intervalleMois: int.tryParse(_intMois.text.trim()) ?? 0,
    );

    try {
      if (m.id == null) {
        await DbHelper.instance.insertMaintenance(m);
      } else {
        await DbHelper.instance.updateMaintenance(m);
      }
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      _snack('Erreur : $e');
      return;
    }

    try {
      await MaintenanceService.instance.verifier();
    } catch (_) {}

    if (mounted) Navigator.pop(context);
  }

  Widget _champ(
    TextEditingController c,
    String label, {
    bool nombre = false,
    int lignes = 1,
    String? suffixe,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: lignes,
        keyboardType: nombre ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, suffixText: suffixe),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aPhoto = _photo != null && File(_photo!).existsSync();
    final d = _date;
    final dateTexte =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.maintenance == null
            ? 'Nouvelle intervention'
            : 'Modifier l\'intervention'),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              dropdownColor: Neon.surface,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [
                for (final t in typesEntretien)
                  DropdownMenuItem(value: t.id, child: Text(t.nom)),
              ],
              onChanged: (v) {
                if (v == null) return;
                final t = typeParId(v);
                setState(() {
                  _type = v;
                  _intKm.text = '${t.intervalleKm}';
                  _intMois.text = '${t.intervalleMois}';
                });
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _choisirDate,
              icon: const Icon(Icons.calendar_today),
              label: Text('Date : $dateTexte'),
            ),
            const SizedBox(height: 12),
            _champ(_km, 'Kilométrage',
                nombre: true, suffixe: 'km', validator: _entierPositif),
            _champ(_cout, 'Coût (facultatif)',
                nombre: true, suffixe: 'DT', validator: _coutValide),
            _champ(_garage, 'Garage (facultatif)'),
            _champ(_remarque, 'Remarques (facultatif)', lignes: 3),
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 8),
              child: Text('Prochaine échéance (0 = pas de règle)',
                  style: TextStyle(color: Neon.dim)),
            ),
            Row(
              children: [
                Expanded(
                  child: _champ(_intKm, 'Tous les',
                      nombre: true,
                      suffixe: 'km',
                      validator: _entierOptionnel),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _champ(_intMois, 'Tous les',
                      nombre: true,
                      suffixe: 'mois',
                      validator: _entierOptionnel),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 8),
              child: Text('Photo de la facture (facultatif)',
                  style: TextStyle(color: Neon.dim)),
            ),
            if (aPhoto)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(File(_photo!),
                      height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prendrePhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Appareil'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prendrePhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galerie'),
                  ),
                ),
                if (aPhoto)
                  IconButton(
                    tooltip: 'Retirer la photo',
                    onPressed: () => setState(() => _photo = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _enregistrer,
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
