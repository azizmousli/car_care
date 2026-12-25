import 'package:flutter/material.dart';

import '../../../data/auth_repository.dart';
import '../data/depense_repository.dart';
import '../models/depense.dart';

class DepenseFormScreen extends StatefulWidget {
  const DepenseFormScreen({super.key, this.depense});

  final Depense? depense; // null = ajout, sinon modification

  @override
  State<DepenseFormScreen> createState() => _DepenseFormScreenState();
}

class _DepenseFormScreenState extends State<DepenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montant = TextEditingController();
  final _note = TextEditingController();
  final _litres = TextEditingController();
  final _prixLitre = TextEditingController();
  String _categorie = categoriesDepense.first;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final d = widget.depense;
    if (d != null) {
      _categorie = d.categorie;
      _date = d.date;
      _montant.text = d.montant.toString();
      _note.text = d.note;
      _litres.text = d.litres?.toString() ?? '';
      _prixLitre.text = d.prixLitre?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _montant.dispose();
    _note.dispose();
    _litres.dispose();
    _prixLitre.dispose();
    super.dispose();
  }

  double? _nombre(String texte) {
    return double.tryParse(texte.trim().replaceAll(',', '.'));
  }

  String? _validerOptionnel(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) return null;
    final n = _nombre(valeur);
    return (n == null || n <= 0) ? 'Nombre invalide' : null;
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) {
      setState(() {
        _date = date;
      });
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final user = (await Auth.repository).currentUser;
    final carburant = _categorie == 'Carburant';
    final depense = Depense(
      id: widget.depense?.id,
      vehicleId: widget.depense?.vehicleId ?? user?.id ?? 0,
      categorie: _categorie,
      montant: _nombre(_montant.text)!,
      date: _date,
      note: _note.text.trim(),
      litres: carburant ? _nombre(_litres.text) : null,
      prixLitre: carburant ? _nombre(_prixLitre.text) : null,
    );
    final repo = await DepenseRepository.instance();
    if (widget.depense == null) {
      await repo.create(depense);
    } else {
      await repo.update(depense);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const clavierNombre = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.depense == null ? 'Nouvelle dépense' : 'Modifier la dépense',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categorie,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: [
                for (final c in categoriesDepense)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (valeur) {
                setState(() {
                  _categorie = valeur!;
                });
              },
            ),
            TextFormField(
              controller: _montant,
              keyboardType: clavierNombre,
              decoration: const InputDecoration(labelText: 'Montant (DT)'),
              validator: (valeur) {
                final n = _nombre(valeur ?? '');
                return (n == null || n <= 0) ? 'Montant obligatoire' : null;
              },
            ),
            if (_categorie == 'Carburant') ...[
              TextFormField(
                controller: _litres,
                keyboardType: clavierNombre,
                decoration: const InputDecoration(labelText: 'Litres'),
                validator: _validerOptionnel,
              ),
              TextFormField(
                controller: _prixLitre,
                keyboardType: clavierNombre,
                decoration: const InputDecoration(labelText: 'Prix au litre'),
                validator: _validerOptionnel,
              ),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _choisirDate,
            ),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _enregistrer,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}