import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/auth_repository.dart';
import '../data/depense_repository.dart';
import '../models/depense.dart';

class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key});

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  double? _budget; // plafond mensuel
  double _depenseMois = 0;
  String _cle = '';

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final user = (await Auth.repository).currentUser;
    final vehicleId = user?.id ?? 0;
    final prefs = await SharedPreferences.getInstance();
    final repo = await DepenseRepository.instance();
    final toutes = await repo.list(vehicleId: vehicleId);
    final maintenant = DateTime.now();
    final duMois = toutes
        .where((d) =>
            d.date.year == maintenant.year &&
            d.date.month == maintenant.month)
        .toList();
    if (!mounted) return;
    setState(() {
      _cle = 'budget_mensuel_$vehicleId';
      _budget = prefs.getDouble(_cle);
      _depenseMois = totalDepenses(duMois);
    });
  }

  Future<void> _modifier() async {
    var saisie = _budget?.toString() ?? '';
    final valeur = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Budget mensuel (DT)'),
        content: TextFormField(
          initialValue: saisie,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => saisie = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, saisie),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (valeur == null || _cle.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final montant = double.tryParse(valeur.trim().replaceAll(',', '.'));
    if (valeur.trim().isEmpty) {
      await prefs.remove(_cle); // champ vide : supprimer le budget
    } else if (montant != null && montant > 0) {
      await prefs.setDouble(_cle, montant);
    }
    await _charger();
  }

  @override
  Widget build(BuildContext context) {
    final budget = _budget;
    final depasse = budget != null && _depenseMois > budget;
    var texte = 'Touchez pour définir un plafond';
    if (budget != null) {
      final ecart = (budget - _depenseMois).abs().toStringAsFixed(3);
      texte = '${_depenseMois.toStringAsFixed(3)} / '
          '${budget.toStringAsFixed(3)} DT\n'
          '${depasse ? 'Budget dépassé de' : 'Reste'} $ecart DT';
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      color: depasse ? Colors.red.shade100 : null,
      child: ListTile(
        leading: Icon(
          depasse ? Icons.warning : Icons.savings,
          color: depasse ? Colors.red : null,
        ),
        title: const Text('Budget du mois'),
        subtitle: Text(texte),
        trailing: const Icon(Icons.edit),
        onTap: _modifier,
      ),
    );
  }
}