import 'package:flutter/material.dart';

import '../../../data/auth_repository.dart';
import '../../../theme/app_colors.dart';
import '../data/depense_repository.dart';
import '../models/depense.dart';
import 'depense_form_screen.dart';
import '../widgets/budget_card.dart';
import '../widgets/resume_categories.dart';

class DepenseListScreen extends StatefulWidget {
  const DepenseListScreen({super.key});

  @override
  State<DepenseListScreen> createState() => _DepenseListScreenState();
}

class _DepenseListScreenState extends State<DepenseListScreen> {
  String? _categorie;
  DateTimeRange? _periode;
  late Future<List<Depense>> _depenses;

  @override
  void initState() {
    super.initState();
    _depenses = _charger();
  }

  Future<List<Depense>> _charger() async {
    final user = (await Auth.repository).currentUser;
    final repo = await DepenseRepository.instance();
    return repo.list(
      vehicleId: user?.id ?? 0,
      categorie: _categorie,
      du: _periode?.start,
      au: _periode?.end,
    );
  }

  void _actualiser() {
    setState(() {
      _depenses = _charger();
    });
  }

  Future<void> _choisirPeriode() async {
    final periode = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _periode,
    );
    if (periode != null) {
      _periode = periode;
      _actualiser();
    }
  }
  Future<void> _ouvrirFormulaire([Depense? depense]) async {
    final modifie = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DepenseFormScreen(depense: depense),
      ),
    );
    if (modifie == true && mounted) _actualiser();
  }
    Future<void> _supprimer(Depense d) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text('Supprimer la dépense "${d.categorie}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true) return;
    final repo = await DepenseRepository.instance();
    await repo.delete(d.id!);
    if (mounted) _actualiser();
  }
  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Budget et dépenses')),
            floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Depense>>(
        future: _depenses,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final liste = snapshot.data!;
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: ListTile(
                  title: const Text('Total'),
                  trailing: Text(
                    '${totalDepenses(liste).toStringAsFixed(3)} DT',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const BudgetCard(),
              ResumeCategories(depenses: liste),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    DropdownButton<String?>(
                      value: _categorie,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Toutes'),
                        ),
                        for (final c in categoriesDepense)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (valeur) {
                        _categorie = valeur;
                        _actualiser();
                      },
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _choisirPeriode,
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _periode == null
                            ? 'Période'
                            : '${_date(_periode!.start)} - ${_date(_periode!.end)}',
                      ),
                    ),
                    if (_periode != null)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _periode = null;
                          _actualiser();
                        },
                      ),
                  ],
                ),
              ),
              Expanded(
                child: liste.isEmpty
                    ? const Center(child: Text('Aucune dépense'))
                    : ListView.builder(
                        itemCount: liste.length,
                        itemBuilder: (context, index) {
                          final d = liste[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              onTap: () => _ouvrirFormulaire(d),
                              title: Text(d.categorie),
                              subtitle: Text('${_date(d.date)}  ${d.note}'),
                            trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${d.montant.toStringAsFixed(3)} DT'),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _supprimer(d),
                                  ),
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
      ),
    );
  }
}