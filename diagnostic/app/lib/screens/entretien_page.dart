import 'dart:io';
import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/maintenance.dart';
import '../models/vehicule.dart';
import '../services/maintenance_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'entretien_form_page.dart';

class EntretienPage extends StatefulWidget {
  const EntretienPage({super.key});

  @override
  State<EntretienPage> createState() => _EntretienPageState();
}

class _EntretienPageState extends State<EntretienPage> {
  Vehicule? _v;
  List<Maintenance> _liste = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      await MaintenanceService.instance.migrerAnciennesDonnees();
    } catch (_) {}
    final v = await DbHelper.instance.vehiculeActif();
    final l = v == null
        ? <Maintenance>[]
        : await DbHelper.instance.maintenancesDuVehicule(v.id!);
    if (!mounted) return;
    setState(() {
      _v = v;
      _liste = l;
      _loading = false;
    });
    try {
      await MaintenanceService.instance.verifier();
    } catch (_) {}
  }

  Future<void> _ouvrirForm({Maintenance? m, String? type}) async {
    if (_v == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntretienFormPage(
          vehicule: _v!,
          maintenance: m,
          typeInitial: type,
        ),
      ),
    );
    await _charger();
  }

  Future<void> _supprimer(Maintenance m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer cette intervention ?'),
        content: const Text('La photo de facture sera aussi supprimée.'),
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
    try {
      if (m.photoFacture != null) {
        final f = File(m.photoFacture!);
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
    await DbHelper.instance.deleteMaintenance(m.id!);
    await _charger();
  }

  // ---------- Onglet Échéances ----------
  Widget _carteEcheance(Echeance e) {
    final (couleur, label) = switch (e.statut) {
      Statut.jamais => (Neon.dim, 'Jamais enregistré'),
      Statut.aJour => (Neon.green, 'À jour'),
      Statut.bientot => (Neon.orange, 'Bientôt dû'),
      Statut.retard => (Neon.pink, 'En retard'),
    };

    final details = <String>[];
    final rk = e.resteKm;
    final pk = e.prochainKm;
    if (rk != null && pk != null) {
      details.add(rk >= 0
          ? 'Prochain : $pk km (dans $rk km)'
          : 'Dépassé de ${-rk} km');
    }
    final rj = e.resteJours;
    final pd = e.prochaineDate;
    if (rj != null && pd != null) {
      details.add(rj >= 0
          ? 'Date : ${formatJour(pd)} (dans $rj j)'
          : 'Date dépassée depuis ${-rj} j');
    }
    final d = e.derniere;
    if (d != null) {
      details.add('Dernier : ${d.kilometrage} km, ${formatJourIso(d.date)}');
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        glow: couleur,
        child: Row(
          children: [
            Icon(e.type.icone, color: couleur, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.type.nom,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(label,
                      style: TextStyle(
                          color: couleur,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(details.join('\n'),
                        style:
                            const TextStyle(color: Neon.dim, fontSize: 12)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _ouvrirForm(type: e.type.id),
              child: const Text('Fait'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ongletEcheances() {
    final v = _v!;
    final ech = MaintenanceService.instance.calculer(v, _liste);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        GlassCard(
          child: Row(
            children: [
              const Icon(Icons.speed, color: Neon.cyan),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${v.nom} • ${v.kilometrage} km',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final e in ech) _carteEcheance(e),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Touchez « Fait » après un entretien : la prochaine échéance '
            'est calculée selon le kilométrage et la date.',
            style: TextStyle(color: Neon.dim, fontSize: 12),
          ),
        ),
      ],
    );
  }

  // ---------- Onglet Historique ----------
  Widget _ongletHistorique() {
    if (_liste.isEmpty) {
      return const Center(
        child: Text('Aucune intervention enregistrée',
            style: TextStyle(color: Neon.dim)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      itemCount: _liste.length,
      itemBuilder: (_, i) {
        final m = _liste[i];
        final t = typeParId(m.type);
        final aPhoto =
            m.photoFacture != null && File(m.photoFacture!).existsSync();
        final infos = <String>[
          '${formatJourIso(m.date)} • ${m.kilometrage} km',
          if (m.cout != null) '${m.cout!.toStringAsFixed(2)} DT',
          if (m.garage.isNotEmpty) m.garage,
        ];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: aPhoto
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(m.photoFacture!),
                          width: 48, height: 48, fit: BoxFit.cover),
                    )
                  : Icon(t.icone, color: Neon.cyan, size: 34),
              title: Row(
                children: [
                  Flexible(
                    child: Text(t.nom,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Neon.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Terminé',
                        style: TextStyle(fontSize: 11, color: Neon.green)),
                  ),
                ],
              ),
              subtitle: Text(infos.join(' • '),
                  style: const TextStyle(color: Neon.dim)),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _supprimer(m),
              ),
              onTap: () => _ouvrirForm(m: m),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Entretien'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Échéances'),
              Tab(text: 'Historique'),
            ],
          ),
        ),
        floatingActionButton: _v == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _ouvrirForm(),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter'),
              ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _v == null
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Ajoutez d\'abord un véhicule (Accueil → carte du véhicule).',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Neon.dim),
                      ),
                    ),
                  )
                : TabBarView(
                    children: [
                      _ongletEcheances(),
                      _ongletHistorique(),
                    ],
                  ),
      ),
    );
  }
}
