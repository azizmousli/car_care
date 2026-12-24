import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/auth_repository.dart';
import '../../../theme/app_colors.dart';
import '../data/maintenance_repository.dart';
import '../models/intervention.dart';
import '../services/vibration_service.dart';
import '../utils.dart';
import 'vibration_test_screen.dart';

class InterventionFormScreen extends StatefulWidget {
  const InterventionFormScreen({super.key, this.intervention});

  final Intervention? intervention;

  @override
  State<InterventionFormScreen> createState() => _InterventionFormScreenState();
}

class _InterventionFormScreenState extends State<InterventionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mileage;
  late final TextEditingController _garage;
  late final TextEditingController _cost;
  late final TextEditingController _notes;
  late String _type;
  late DateTime _date;
  double? _vibAvg;
  double? _vibPeak;
  bool _saving = false;

  bool get _isEdit => widget.intervention != null;

  @override
  void initState() {
    super.initState();
    final i = widget.intervention;
    _type = i?.type ?? maintenanceTypes.first;
    _date = i?.date ?? DateTime.now();
    _mileage = TextEditingController(text: i == null ? '' : '${i.mileage}');
    _garage = TextEditingController(text: i?.garage ?? '');
    _cost = TextEditingController(
      text: (i == null || i.cost == 0) ? '' : '${i.cost}',
    );
    _notes = TextEditingController(text: i?.notes ?? '');
    _vibAvg = i?.vibrationAvg;
    _vibPeak = i?.vibrationPeak;
  }

  @override
  void dispose() {
    _mileage.dispose();
    _garage.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _runVibrationTest() async {
    final result = await Navigator.of(context).push<VibrationResult>(
      MaterialPageRoute(builder: (_) => const VibrationTestScreen()),
    );
    if (result != null) {
      setState(() {
        _vibAvg = result.average;
        _vibPeak = result.peak;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = await MaintenanceRepository.instance();
    final existing = widget.intervention;
    final vehicleId =
        existing?.vehicleId ?? ((await Auth.repository).currentUser?.id ?? 0);
    final item = Intervention(
      id: existing?.id,
      vehicleId: vehicleId,
      type: _type,
      date: _date,
      mileage: int.parse(_mileage.text.trim()),
      garage: _garage.text.trim(),
      cost: double.tryParse(_cost.text.trim().replaceAll(',', '.')) ?? 0,
      notes: _notes.text.trim(),
      vibrationAvg: _vibAvg,
      vibrationPeak: _vibPeak,
    );
    if (existing == null) {
      await repo.create(item);
    } else {
      await repo.update(item);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Modifier l\'intervention' : 'Nouvelle intervention',
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: _dec('Type d\'entretien', iconForType(_type)),
              items: [
                for (final t in maintenanceTypes)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: _dec('Date', Icons.event),
                child: Text(formatDate(_date)),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _mileage,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _dec('Kilométrage (km)', Icons.speed),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Obligatoire';
                if (int.tryParse(v.trim()) == null) return 'Nombre invalide';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _garage,
              decoration: _dec('Garage', Icons.store),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _dec('Coût (DT)', Icons.payments),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim().replaceAll(',', '.'));
                if (n == null || n < 0) return 'Montant invalide';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: _dec('Notes', Icons.notes),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.vibration, color: AppColors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _vibAvg == null
                          ? 'Test de vibration : non effectué'
                          : 'Moyenne ${_vibAvg!.toStringAsFixed(2)} • Pic ${_vibPeak?.toStringAsFixed(2)} m/s²',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                  TextButton(
                    onPressed: _runVibrationTest,
                    child: Text(_vibAvg == null ? 'Lancer' : 'Refaire'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(_isEdit ? 'Enregistrer' : 'Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
