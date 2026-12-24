import 'dart:io';
import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';
import '../models/vehicule.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class VehiculesPage extends StatefulWidget {
  const VehiculesPage({super.key});

  @override
  State<VehiculesPage> createState() => _VehiculesPageState();
}

class _VehiculesPageState extends State<VehiculesPage> {
  late Future<List<Vehicule>> _future;

  @override
  void initState() {
    super.initState();
    _future = DbHelper.instance.vehicules();
  }

  void _recharger() {
    if (!mounted) return;
    setState(() {
      _future = DbHelper.instance.vehicules();
    });
  }

  Future<void> _ouvrirFormulaire([Vehicule? v]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehiculeFormPage(vehicule: v)),
    );
    _recharger();
  }

  Future<void> _ouvrirDetails(Vehicule v) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehiculeDetailPage(vehicule: v)),
    );
    _recharger();
  }

  Future<void> _supprimer(Vehicule v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Supprimer ${v.nom} ?'),
        content: const Text(
            'Tous les diagnostics et photos de ce véhicule seront supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final diags = await DbHelper.instance.diagnosticsDuVehicule(v.id!);
    await DbHelper.instance.supprimerVehicule(v.id!);
    for (final d in diags) {
      try {
        if (d.photoPath != null) {
          final f = File(d.photoPath!);
          if (await f.exists()) await f.delete();
        }
        await ReminderService.instance.cancel(d.id!);
      } catch (_) {}
    }
    _recharger();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes véhicules')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: FutureBuilder<List<Vehicule>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erreur : ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final liste = snap.data!;
          if (liste.isEmpty) {
            return const Center(
              child: Text('Aucun véhicule. Touchez « Ajouter ».',
                  style: TextStyle(color: Neon.dim)),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
            children: [
              for (final v in liste)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    glow: v.actif ? Neon.green : Neon.cyan,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        v.actif ? Icons.check_circle : Icons.directions_car,
                        color: v.actif ? Neon.green : Neon.cyan,
                      ),
                      title: Row(
                        children: [
                          Flexible(child: Text('${v.nom} (${v.annee})')),
                          if (v.actif)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Neon.green.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('Active',
                                  style: TextStyle(
                                      fontSize: 11, color: Neon.green)),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        '${v.immatriculation} • ${v.kilometrage} km • '
                        '${v.carburant}',
                      ),
                      onTap: () async {
                        await DbHelper.instance.activerVehicule(v.id!);
                        _recharger();
                      },
                      trailing: PopupMenuButton<String>(
                        onSelected: (choix) {
                          if (choix == 'details') _ouvrirDetails(v);
                          if (choix == 'modifier') _ouvrirFormulaire(v);
                          if (choix == 'supprimer') _supprimer(v);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                              value: 'details', child: Text('Détails')),
                          PopupMenuItem(
                              value: 'modifier', child: Text('Modifier')),
                          PopupMenuItem(
                              value: 'supprimer', child: Text('Supprimer')),
                        ],
                      ),
                    ),
                  ),
                ),
              const Text(
                'Touchez un véhicule pour le sélectionner.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Neon.dim, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Détails d'un véhicule
// ---------------------------------------------------------------------------
class VehiculeDetailPage extends StatefulWidget {
  final Vehicule vehicule;
  const VehiculeDetailPage({super.key, required this.vehicule});

  @override
  State<VehiculeDetailPage> createState() => _VehiculeDetailPageState();
}

class _VehiculeDetailPageState extends State<VehiculeDetailPage> {
  late Future<List<Diagnostic>> _future;
  late bool _actif = widget.vehicule.actif;

  @override
  void initState() {
    super.initState();
    _future = DbHelper.instance.diagnosticsDuVehicule(widget.vehicule.id!);
  }

  Widget _ligne(String label, String valeur) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
                child: Text(label, style: const TextStyle(color: Neon.dim))),
            Text(valeur, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicule;
    return Scaffold(
      appBar: AppBar(title: Text(v.nom)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            glow: _actif ? Neon.green : Neon.cyan,
            child: Column(
              children: [
                _ligne('Marque', v.marque),
                _ligne('Modèle', v.modele),
                _ligne('Année', '${v.annee}'),
                _ligne('Immatriculation', v.immatriculation),
                _ligne('Kilométrage', '${v.kilometrage} km'),
                _ligne('Motorisation', v.moteur.isEmpty ? '—' : v.moteur),
                _ligne('Carburant', v.carburant),
                _ligne('Statut', _actif ? 'Active' : 'Inactive'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Diagnostic>>(
            future: _future,
            builder: (c, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final l = snap.data!;
              final actifs = l.where((d) => d.etat == 'actif').length;
              final urgents = l
                  .where((d) => d.etat == 'actif' && d.gravite == 'urgent')
                  .length;
              return GlassCard(
                glow: urgents > 0 ? Neon.pink : Neon.cyan,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Diagnostics',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _ligne('Total', '${l.length}'),
                    _ligne('Actifs', '$actifs'),
                    _ligne('Résolus', '${l.length - actifs}'),
                    _ligne('Urgents actifs', '$urgents'),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          if (!_actif)
            FilledButton.icon(
              onPressed: () async {
                await DbHelper.instance.activerVehicule(v.id!);
                if (mounted) setState(() => _actif = true);
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('Définir comme véhicule actif'),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Formulaire véhicule
// ---------------------------------------------------------------------------
class VehiculeFormPage extends StatefulWidget {
  final Vehicule? vehicule;
  const VehiculeFormPage({super.key, this.vehicule});

  @override
  State<VehiculeFormPage> createState() => _VehiculeFormPageState();
}

class _VehiculeFormPageState extends State<VehiculeFormPage> {
  final _key = GlobalKey<FormState>();
  late final _marque = TextEditingController(text: widget.vehicule?.marque);
  late final _modele = TextEditingController(text: widget.vehicule?.modele);
  late final _annee =
      TextEditingController(text: widget.vehicule?.annee.toString());
  late final _immat =
      TextEditingController(text: widget.vehicule?.immatriculation);
  late final _km =
      TextEditingController(text: widget.vehicule?.kilometrage.toString());
  late final _moteur = TextEditingController(text: widget.vehicule?.moteur);
  late String _carburant = widget.vehicule?.carburant ?? 'Essence';
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_marque, _modele, _annee, _immat, _km, _moteur]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _champ(
    TextEditingController c,
    String label, {
    bool nombre = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: nombre ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  String? _requis(String? v) =>
      (v ?? '').trim().isEmpty ? 'Champ obligatoire' : null;

  void _snack(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _enregistrer() async {
    if (!_key.currentState!.validate() || _saving) return;

    final immat = _immat.text.trim();
    if (await DbHelper.instance.immatExiste(immat, sauf: widget.vehicule?.id)) {
      _snack('Cette immatriculation existe déjà.');
      return;
    }

    final km = int.parse(_km.text.trim());
    final ancien = widget.vehicule?.kilometrage;
    if (ancien != null && km < ancien) {
      _snack('Le kilométrage ne peut pas être inférieur à $ancien km.');
      return;
    }

    setState(() => _saving = true);
    final v = Vehicule(
      id: widget.vehicule?.id,
      marque: _marque.text.trim(),
      modele: _modele.text.trim(),
      annee: int.parse(_annee.text.trim()),
      immatriculation: immat,
      kilometrage: km,
      moteur: _moteur.text.trim(),
      carburant: _carburant,
    );
    if (v.id == null) {
      await DbHelper.instance.ajouterVehicule(v);
    } else {
      await DbHelper.instance.modifierVehicule(v);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicule == null
            ? 'Nouveau véhicule'
            : 'Modifier le véhicule'),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _champ(_marque, 'Marque', validator: _requis),
            _champ(_modele, 'Modèle', validator: _requis),
            _champ(_annee, 'Année', nombre: true, validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              return n == null || n < 1950 || n > DateTime.now().year + 1
                  ? 'Année invalide'
                  : null;
            }),
            _champ(_immat, 'Immatriculation', validator: _requis),
            _champ(_km, 'Kilométrage', nombre: true, validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              return n == null || n < 0 ? 'Entrez un nombre positif' : null;
            }),
            _champ(_moteur, 'Motorisation (ex : 1.2 TSI)'),
            DropdownButtonFormField<String>(
              initialValue: _carburant,
              dropdownColor: Neon.surface,
              decoration: const InputDecoration(labelText: 'Carburant'),
              items: [
                for (final c in [
                  'Essence',
                  'Diesel',
                  'GPL',
                  'Hybride',
                  'Électrique',
                ])
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (c) => setState(() => _carburant = c ?? _carburant),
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
