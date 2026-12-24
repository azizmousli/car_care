import '../data/db_helper.dart';
import 'ai_stream.dart';
import 'chatbot_service.dart';

/// Assistant IA : essaie le serveur (streaming), sinon bascule sur le mode
/// hors ligne local (ChatbotService).
///
/// Utilisation dans la page chat :
///   await for (final morceau in AiService.instance.repondre(historique)) {
///     setState(() => texte += morceau);
///   }
///   if (!AiService.instance.enLigne) { /* afficher « Hors ligne » */ }
class AiService {
  AiService._();
  static final AiService instance = AiService._();

  final ChatbotService _local = ChatbotService();

  /// Vrai si la dernière réponse est venue du serveur IA.
  bool enLigne = true;

  /// Dernière erreur technique (utile pour le mode debug).
  String? derniereErreur;

  /// Contexte supplémentaire facultatif (entretiens, coûts...) : branchez ici
  /// votre générateur de contexte, il sera ajouté aux données de base.
  Future<String> Function()? contexteSupplementaire;

  /// Données réelles du véhicule actif et de ses diagnostics.
  Future<String> _contexte() async {
    final b = StringBuffer('Date du jour : '
        '${DateTime.now().toIso8601String().substring(0, 10)}\n');
    try {
      final v = await DbHelper.instance.vehiculeActif();
      if (v == null) {
        b.writeln('Aucun véhicule enregistré.');
      } else {
        b.writeln('Véhicule actif : ${v.nom} (${v.annee}), '
            'immatriculation ${v.immatriculation}, ${v.kilometrage} km, '
            'carburant ${v.carburant}'
            '${v.moteur.isEmpty ? '' : ', moteur ${v.moteur}'}.');
        final diags = await DbHelper.instance.diagnosticsDuVehicule(v.id!);
        final actifs = diags.where((d) => d.etat == 'actif').toList();
        final resolus = diags.where((d) => d.etat != 'actif').toList();

        b.writeln('Diagnostics actifs (${actifs.length}) :');
        for (final d in actifs.take(15)) {
          b.writeln('- ${d.voyant} | gravité ${d.gravite} | '
              '${d.date.length >= 10 ? d.date.substring(0, 10) : d.date} | '
              '${d.kilometrage} km'
              '${d.causeProbable.isEmpty ? '' : ' | cause : ${d.causeProbable}'}');
        }
        b.writeln('Diagnostics résolus (${resolus.length}) :');
        for (final d in resolus.take(15)) {
          b.writeln('- ${d.voyant} | '
              '${d.date.length >= 10 ? d.date.substring(0, 10) : d.date} | '
              '${d.kilometrage} km'
              '${d.cout == null ? '' : ' | coût ${d.cout} DT'}');
        }

        // Voyants récurrents (au moins 2 fois)
        final compte = <String, int>{};
        for (final d in diags) {
          compte[d.voyant] = (compte[d.voyant] ?? 0) + 1;
        }
        final rec = compte.entries.where((e) => e.value >= 2).toList();
        if (rec.isNotEmpty) {
          b.writeln('Voyants récurrents : '
              '${rec.map((e) => '${e.key} (${e.value}x)').join(', ')}');
        }
      }
    } catch (e) {
      b.writeln('(Données du véhicule indisponibles)');
    }
    try {
      final extra = await contexteSupplementaire?.call();
      if (extra != null && extra.isNotEmpty) b.writeln(extra);
    } catch (_) {}
    return b.toString();
  }

  /// [messages] : historique {'role': 'user'|'assistant', 'content': '...'}.
  /// Le dernier doit être le message de l'utilisateur.
  Stream<String> repondre(
    List<Map<String, String>> messages, {
    String? imageBase64,
  }) async* {
    var recu = false;
    try {
      final contexte = await _contexte();
      await for (final t in AiStream.repondre(
        messages: messages,
        contexte: contexte,
        imageBase64: imageBase64,
      )) {
        recu = true;
        enLigne = true;
        yield t;
      }
      derniereErreur = null;
      if (recu) return;
      throw Exception('Réponse vide');
    } catch (e) {
      derniereErreur = e.toString();
      if (recu) return; // réponse déjà partiellement affichée : on la garde
    }

    // Secours : mode hors ligne
    enLigne = false;
    final question = messages.isNotEmpty ? messages.last['content'] ?? '' : '';
    yield await _local.repondre(question);
  }
}
