import 'package:shared_preferences/shared_preferences.dart';
import '../data/db_helper.dart';
import '../models/maintenance.dart';
import '../models/vehicule.dart';
import 'reminder_service.dart';

enum Statut { jamais, aJour, bientot, retard }

class Echeance {
  final TypeEntretien type;
  final Maintenance? derniere;
  final int? prochainKm;
  final DateTime? prochaineDate;
  final int? resteKm;
  final int? resteJours;
  final Statut statut;

  const Echeance({
    required this.type,
    required this.statut,
    this.derniere,
    this.prochainKm,
    this.prochaineDate,
    this.resteKm,
    this.resteJours,
  });
}

String _deux(int n) => n.toString().padLeft(2, '0');

String formatJour(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

String formatJourIso(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : formatJour(d);
}

DateTime ajouterMois(DateTime d, int mois) {
  final total = d.month - 1 + mois;
  final annee = d.year + total ~/ 12;
  final m = total % 12 + 1;
  final dernierJour = DateTime(annee, m + 1, 0).day;
  return DateTime(annee, m, d.day > dernierJour ? dernierJour : d.day);
}

class MaintenanceService {
  static final MaintenanceService instance = MaintenanceService._();
  MaintenanceService._();

  /// Calcule l'échéance de chaque type d'entretien (hors « autre »).
  /// [toutes] doit être triée de la plus récente à la plus ancienne.
  List<Echeance> calculer(Vehicule v, List<Maintenance> toutes) {
    final auj = DateTime.now();
    final jour = DateTime(auj.year, auj.month, auj.day);
    final res = <Echeance>[];

    for (final t in typesEntretien) {
      if (t.id == 'autre') continue;
      final liste = toutes.where((m) => m.type == t.id).toList();
      if (liste.isEmpty) {
        res.add(Echeance(type: t, statut: Statut.jamais));
        continue;
      }
      final d = liste.first;

      final int? prochainKm =
          d.intervalleKm > 0 ? d.kilometrage + d.intervalleKm : null;
      DateTime? prochaineDate;
      if (d.intervalleMois > 0) {
        final base = DateTime.tryParse(d.date);
        if (base != null) prochaineDate = ajouterMois(base, d.intervalleMois);
      }

      final int? resteKm =
          prochainKm == null ? null : prochainKm - v.kilometrage;
      final int? resteJours =
          prochaineDate == null ? null : prochaineDate.difference(jour).inDays;

      Statut s;
      if ((resteKm != null && resteKm < 0) ||
          (resteJours != null && resteJours < 0)) {
        s = Statut.retard;
      } else if ((resteKm != null && resteKm <= 1000) ||
          (resteJours != null && resteJours <= 30)) {
        s = Statut.bientot;
      } else {
        s = Statut.aJour;
      }

      res.add(Echeance(
        type: t,
        statut: s,
        derniere: d,
        prochainKm: prochainKm,
        prochaineDate: prochaineDate,
        resteKm: resteKm,
        resteJours: resteJours,
      ));
    }
    return res;
  }

  /// Reprend une seule fois les anciens « Fait » (shared_preferences)
  /// de l'ancienne page Entretien et les met dans SQLite.
  Future<void> migrerAnciennesDonnees() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('maintenance_migree') == true) return;

    final vehicules = await DbHelper.instance.vehicules();
    if (vehicules.isEmpty) return; // on réessaiera quand un véhicule existe

    const anciens = {
      'vidange': 'vidange',
      'filtre_air': 'filtres',
      'freins': 'freins',
      'pneus': 'pneus',
    };
    final aujourdhui = DateTime.now().toIso8601String().substring(0, 10);

    for (final v in vehicules) {
      // L'ancienne page gardait les clés sans suffixe pour le véhicule 1
      final suffixe = v.id == 1 ? '' : '_${v.id}';
      for (final e in anciens.entries) {
        final km = prefs.getInt('dernier_${e.key}$suffixe');
        if (km == null) continue;
        final t = typeParId(e.value);
        await DbHelper.instance.insertMaintenance(Maintenance(
          vehiculeId: v.id!,
          type: e.value,
          date: aujourdhui,
          kilometrage: km,
          remarque: 'Repris de l\'ancien suivi',
          intervalleKm: t.intervalleKm,
          intervalleMois: t.intervalleMois,
        ));
      }
    }
    await prefs.setBool('maintenance_migree', true);
  }

  /// Programme les rappels (7 jours avant la date) et prévient une fois
  /// quand un entretien devient « bientôt dû » ou « en retard ».
  Future<void> verifier() async {
    final v = await DbHelper.instance.vehiculeActif();
    if (v == null) return;
    final toutes = await DbHelper.instance.maintenancesDuVehicule(v.id!);
    final prefs = await SharedPreferences.getInstance();

    for (final e in calculer(v, toutes)) {
      final d = e.derniere;
      if (d == null) continue;

      final idx = typesEntretien.indexOf(e.type);
      final idPlan = 100000 + v.id! * 10 + idx;
      final idNow = 200000 + v.id! * 10 + idx;

      await ReminderService.instance.cancel(idPlan);

      final date = e.prochaineDate;
      if (date != null) {
        final quand = DateTime(date.year, date.month, date.day, 9)
            .subtract(const Duration(days: 7));
        await ReminderService.instance.planifierEntretien(
          idPlan,
          'Entretien à prévoir : ${e.type.nom}',
          '${v.nom} : échéance le ${formatJour(date)}.',
          quand,
        );
      }

      if (e.statut == Statut.bientot || e.statut == Statut.retard) {
        final cle = 'notif_entretien_${v.id}_${e.type.id}';
        final valeur = '${e.statut.name}_${d.id}';
        if (prefs.getString(cle) != valeur) {
          final retard = e.statut == Statut.retard;
          await ReminderService.instance.afficherEntretien(
            idNow,
            retard
                ? 'Entretien en retard : ${e.type.nom}'
                : 'Entretien bientôt dû : ${e.type.nom}',
            v.nom,
          );
          await prefs.setString(cle, valeur);
        }
      }
    }
  }
}
