import '../data/catalogue_voyants.dart';
import '../data/db_helper.dart';
import '../models/voyant.dart';

/// Marqueur ajouté à la fin d'une réponse pour afficher le bouton « garage ».
const String kGarageTag = '[GARAGE]';

class ChatbotService {
  Voyant? _dernier;

  String _norm(String s) {
    const de = 'àâäéèêëîïôöùûüç';
    const vers = 'aaaeeeeiioouuuc';
    var r = s.toLowerCase();
    for (var i = 0; i < de.length; i++) {
      r = r.replaceAll(de[i], vers[i]);
    }
    return r;
  }

  String _libelle(String g) {
    switch (g) {
      case 'urgent':
        return 'Critique';
      case 'a_surveiller':
        return 'À surveiller';
      default:
        return 'Information';
    }
  }

  Voyant? _trouverVoyant(String q) {
    for (final v in catalogue) {
      if (q.contains(_norm(v.nom))) return v;
      if (v.motsCles.any((m) => q.contains(_norm(m)))) return v;
    }
    return null;
  }

  String _fiche(Voyant v) => '🔎 ${v.nom}\n'
      '${v.signification}\n\n'
      'Gravité : ${_libelle(v.gravite)}\n'
      'Cause probable : ${v.cause}\n'
      'Conseil : ${v.conseil}'
      '${v.gravite == 'information' ? '' : '\n$kGarageTag'}';

  String _peutRouler(Voyant v) {
    switch (v.gravite) {
      case 'urgent':
        return 'Non. Pour « ${v.nom} », arrêtez-vous dès que possible en '
            'sécurité et faites contrôler le véhicule avant de reprendre la route.\n$kGarageTag';
      case 'a_surveiller':
        return 'Oui, avec prudence et sur un court trajet. Pour « ${v.nom} », '
            'passez au garage rapidement.\n$kGarageTag';
      default:
        return 'Oui, pas de danger immédiat pour « ${v.nom} ».';
    }
  }

  bool _contient(String q, List<String> mots) => mots.any(q.contains);

  /// Blagues, jeux, sujets sans rapport avec la voiture.
  /// Mots entiers seulement : « annuler » ne doit pas être pris pour « nul ».
  bool _horsSujet(String q) => RegExp(
        r'\b(blague|mdr|lol|haha|hihi|joke|devinette|chanson|poeme|foot|'
        r'football|politique|film|recette|cuisine|horoscope)\b',
      ).hasMatch(q);

  Future<String> repondre(String question) async {
    final q = _norm(question.trim());
    if (q.isEmpty) return 'Écrivez votre question 🙂';

    // Hors sujet : on ne répond pas, on recentre sur la voiture
    if (_horsSujet(q)) {
      return 'Je suis un assistant dédié aux voyants et à l\'entretien de '
          'votre voiture, je ne peux pas répondre à cela. '
          'Quel voyant ou quel problème avez-vous ?';
    }

    // « Salam, voyant huile » doit répondre au voyant, pas seulement saluer
    if (_trouverVoyant(q) == null &&
        _contient(q, ['bonjour', 'salut', 'bonsoir', 'hello', 'salam', 'ahla'])) {
      return 'Bonjour ! Dites-moi quel voyant est allumé '
          '(huile, batterie, ABS, airbag…) ou envoyez une photo.';
    }
    if (_contient(q, ['merci', 'chokran', 'thanks'])) {
      return 'Avec plaisir ! N\'hésitez pas si un autre voyant s\'allume.';
    }

    // Garage / mécanicien / lieu proche
    if (_contient(q, ['garage', 'mecanicien', 'atelier', 'proche', 'pres de moi', 'reparer', 'ou aller'])) {
      return 'Je peux vous ouvrir Google Maps avec les garages autour de vous.\n$kGarageTag';
    }

    if (_contient(q, ['aide', 'help', 'que peux', 'comment ca marche'])) {
      return 'Je peux :\n'
          '• expliquer un voyant (ex : « voyant huile »)\n'
          '• analyser une photo (appareil photo ou galerie)\n'
          '• dire si vous pouvez rouler\n'
          '• donner la cause ou le conseil\n'
          '• résumer vos diagnostics (« mes diagnostics »)\n'
          '• trouver un garage proche (« garage proche »)';
    }
    if (_contient(q, ['liste des voyants', 'quels voyants', 'voyants connus'])) {
      return 'Voyants connus :\n${catalogue.map((v) => '• ${v.nom}').join('\n')}';
    }

    if (_contient(q, ['mes diagnostics', 'mon etat', 'resume', 'bilan', 'en cours', 'actifs'])) {
      final tous = await DbHelper.instance.getAll();
      final actifs = tous.where((d) => d.etat == 'actif').toList();
      if (actifs.isEmpty) {
        return 'Vous n\'avez aucun diagnostic actif. Tout est en ordre ✅';
      }
      final urg = actifs.where((d) => d.gravite == 'urgent').length;
      final surv = actifs.where((d) => d.gravite == 'a_surveiller').length;
      final liste = actifs
          .take(5)
          .map((d) => '• ${d.voyant} (${_libelle(d.gravite)}, ${d.kilometrage} km)')
          .join('\n');
      return '${actifs.length} diagnostic(s) actif(s) : '
          '$urg critique(s), $surv à surveiller.\n\n$liste'
          '${urg > 0 ? '\n$kGarageTag' : ''}';
    }

    final v = _trouverVoyant(q);
    if (v != null) _dernier = v;
    final cible = v ?? _dernier;

    if (cible != null) {
      if (_contient(q, ['rouler', 'conduire', 'continuer', 'trajet', 'autoroute'])) {
        return _peutRouler(cible);
      }
      if (_contient(q, ['cause', 'pourquoi', 'origine'])) {
        return 'Causes possibles pour « ${cible.nom} » : ${cible.cause}';
      }
      if (_contient(q, ['conseil', 'que faire', 'quoi faire', 'solution', 'faut'])) {
        return 'Conseil pour « ${cible.nom} » : ${cible.conseil}';
      }
      if (_contient(q, ['grave', 'danger', 'urgent'])) {
        return '« ${cible.nom} » : gravité ${_libelle(cible.gravite)}. ${cible.conseil}';
      }
      if (v != null) return _fiche(v);
    }

    return 'Je n\'ai pas reconnu ce voyant. Essayez : huile, batterie, '
        'température, ABS, airbag, moteur, pneus ou carburant. '
        'Tapez « aide » pour voir ce que je sais faire.';
  }
}
