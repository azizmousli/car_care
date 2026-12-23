import 'package:flutter/material.dart';

import '../../../data/auth_repository.dart';
import '../../../theme/app_colors.dart';
import '../data/maintenance_repository.dart';
import '../models/intervention.dart';
import '../utils.dart';
import 'intervention_detail_screen.dart';
import 'intervention_form_screen.dart';

class MaintenanceListScreen extends StatefulWidget {
  const MaintenanceListScreen({super.key});

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen> {
  String? _type;
  DateTimeRange? _range;
  late Future<List<Intervention>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Intervention>> _load() async {
    final repo = await MaintenanceRepository.instance();
    final user = (await Auth.repository).currentUser;
    return repo.list(
      vehicleId: user?.id ?? 0,
      type: _type,
      from: _range?.start,
      to: _range?.end,
    );
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _range,
    );
    if (picked != null) {
      _range = picked;
      _reload();
    }
  }

  Future<void> _openForm() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const InterventionFormScreen()));
    _reload();
  }

  Future<void> _openDetail(Intervention item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => InterventionDetailScreen(item: item)),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Entretien'),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String?>(
                    value: _type,
                    isExpanded: true,
                    hint: const Text('Tous les types'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Tous les types'),
                      ),
                      for (final t in maintenanceTypes)
                        DropdownMenuItem<String?>(value: t, child: Text(t)),
                    ],
                    onChanged: (value) {
                      _type = value;
                      _reload();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _pickRange,
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    _range == null
                        ? 'Période'
                        : '${formatDate(_range!.start)} - ${formatDate(_range!.end)}',
                  ),
                ),
                if (_range != null)
                  IconButton(
                    onPressed: () {
                      _range = null;
                      _reload();
                    },
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Intervention>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur : ${snapshot.error}'));
                }
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Aucune intervention. Appuyez sur Ajouter pour commencer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _InterventionTile(
                      item: item,
                      onTap: () => _openDetail(item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InterventionTile extends StatelessWidget {
  const _InterventionTile({required this.item, required this.onTap});

  final Intervention item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.blueSoft,
          child: Icon(iconForType(item.type), color: AppColors.blue),
        ),
        title: Text(
          item.type,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          '${formatDate(item.date)} • ${item.mileage} km'
          '${item.garage.isEmpty ? '' : '\n${item.garage}'}',
        ),
        isThreeLine: item.garage.isNotEmpty,
        trailing: Text(
          '${item.cost.toStringAsFixed(item.cost % 1 == 0 ? 0 : 2)} DT',
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
