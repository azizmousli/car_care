import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../data/maintenance_repository.dart';
import '../models/intervention.dart';
import '../utils.dart';
import 'intervention_form_screen.dart';

class InterventionDetailScreen extends StatefulWidget {
  const InterventionDetailScreen({super.key, required this.item});

  final Intervention item;

  @override
  State<InterventionDetailScreen> createState() =>
      _InterventionDetailScreenState();
}

class _InterventionDetailScreenState extends State<InterventionDetailScreen> {
  late Intervention _item = widget.item;

  Future<void> _edit() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InterventionFormScreen(intervention: _item),
      ),
    );
    final repo = await MaintenanceRepository.instance();
    final fresh = await repo.getById(_item.id!);
    if (!mounted) return;
    if (fresh == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _item = fresh);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: const Text(
          'Cette intervention sera supprimée définitivement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = await MaintenanceRepository.instance();
    await repo.delete(_item.id!);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.blue),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.muted, fontSize: 13),
      ),
      subtitle: Text(
        value.isEmpty ? '-' : value,
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = _item;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(i.type),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
          IconButton(onPressed: _delete, icon: const Icon(Icons.delete)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _row(iconForType(i.type), 'Type', i.type),
                _row(Icons.event, 'Date', formatDate(i.date)),
                _row(Icons.speed, 'Kilométrage', '${i.mileage} km'),
                _row(Icons.store, 'Garage', i.garage),
                _row(Icons.payments, 'Coût', '${i.cost} DT'),
                _row(Icons.notes, 'Notes', i.notes),
                _row(
                  Icons.vibration,
                  'Vibration',
                  i.vibrationAvg == null
                      ? 'Non mesurée'
                      : 'Moyenne ${i.vibrationAvg!.toStringAsFixed(2)} • Pic ${i.vibrationPeak?.toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
