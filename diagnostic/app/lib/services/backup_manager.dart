import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';
import '../models/vehicule.dart';

class BackupManager {
  /// Exporte les véhicules et tous leurs diagnostics.
  /// Retourne false s'il n'y a aucun diagnostic.
  static Future<bool> exporter() async {
    final vehicules = await DbHelper.instance.vehicules();
    final diags = <Map<String, dynamic>>[];

    for (final v in vehicules) {
      for (final d in await DbHelper.instance.diagnosticsDuVehicule(v.id!)) {
        diags.add({
          ...d.toMap()..remove('id'),
          'vehiculeImmat': v.immatriculation,
        });
      }
    }
    // Diagnostics sans véhicule (cas où aucun véhicule n'existe encore)
    if (vehicules.isEmpty) {
      for (final d in await DbHelper.instance.getAll()) {
        diags.add(d.toMap()..remove('id'));
      }
    }
    if (diags.isEmpty) return false;

    final data = {
      'app': 'car_care',
      'version': 2,
      'vehicules': [for (final v in vehicules) v.toMap()],
      'diagnostics': diags,
    };

    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(':', '-');
    final file = File(p.join(dir.path, 'carcare_sauvegarde_$stamp.json'));
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Sauvegarde Car Care'),
    );
    return true;
  }

  /// Restaure depuis un fichier .json. Retourne un message, ou null si annulé.
  static Future<String?> restaurer() async {
    final res = await FilePicker.pickFiles(type: FileType.any);
    if (res.isEmpty || res.first.path == null) return null;

    try {
      final texte = await File(res.first.path!).readAsString();
      final json = jsonDecode(texte) as Map<String, dynamic>;
      final items = json['diagnostics'] as List;
      final vehs = (json['vehicules'] as List?) ?? const [];

      // 1) Véhicules manquants (fichier v2)
      var vAjoutes = 0;
      for (final e in vehs) {
        final m = Map<String, dynamic>.from(e as Map);
        final v = Vehicule.fromMap({...m, 'id': null, 'actif': 0});
        if (await DbHelper.instance.vehiculeParImmat(v.immatriculation) ==
            null) {
          await DbHelper.instance.ajouterVehicule(v);
          vAjoutes++;
        }
      }

      // 2) Diagnostics, sans doublons, dans le bon véhicule
      final cles = <int, Set<String>>{}; // clé 0 = sans véhicule
      var ajoutes = 0;
      var ignores = 0;

      for (final e in items) {
        final m = Map<String, dynamic>.from(e as Map);
        final immat = m['vehiculeImmat'] as String?;
        final d = Diagnostic.fromMap(m);

        // Fichier v1 (pas d'immatriculation) : véhicule actif
        final cible = immat == null
            ? await DbHelper.instance.vehiculeActif()
            : await DbHelper.instance.vehiculeParImmat(immat);
        final cibleId = cible?.id;

        final ensemble = cles[cibleId ?? 0] ??= {
          for (final x in cibleId == null
              ? await DbHelper.instance.getAll()
              : await DbHelper.instance.diagnosticsDuVehicule(cibleId))
            '${x.voyant}|${x.date}'
        };

        final cle = '${d.voyant}|${d.date}';
        if (ensemble.contains(cle)) {
          ignores++;
          continue;
        }
        if (cibleId == null) {
          await DbHelper.instance.insert(d);
        } else {
          await DbHelper.instance.insertPourVehicule(d, cibleId);
        }
        ensemble.add(cle);
        ajoutes++;
      }

      return '$ajoutes diagnostic(s) ajouté(s), $ignores ignoré(s) (déjà présents)'
          '${vAjoutes > 0 ? ', $vAjoutes véhicule(s) ajouté(s)' : ''}. '
          'Les photos ne sont pas incluses.';
    } catch (_) {
      return 'Fichier invalide : choisissez un fichier .json de sauvegarde.';
    }
  }
}