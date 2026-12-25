// Analyse une phrase dictée, ex : "carburant quarante dinars"

class DepenseVocale {
  DepenseVocale({this.categorie, this.montant, this.litres});

  final String? categorie;
  final double? montant;
  final double? litres;
}

const Map<String, List<String>> _motsCles = {
  'Carburant': ['carburant', 'essence', 'gasoil', 'gazoil', 'diesel'],
  'Entretien': ['entretien', 'vidange', 'pneu', 'frein', 'réparation'],
  'Assurance': ['assurance'],
  'Taxe': ['taxe', 'vignette'],
  'Parking': ['parking', 'stationnement'],
  'Péage': ['péage', 'peage'],
  'Amende': ['amende', 'contravention'],
  'Autre': ['autre', 'lavage'],
};

const Map<String, int> _nombres = {
  'un': 1, 'une': 1, 'deux': 2, 'trois': 3, 'quatre': 4, 'cinq': 5,
  'six': 6, 'sept': 7, 'huit': 8, 'neuf': 9, 'dix': 10, 'onze': 11,
  'douze': 12, 'treize': 13, 'quatorze': 14, 'quinze': 15, 'seize': 16,
  'vingt': 20, 'vingts': 20, 'trente': 30, 'quarante': 40,
  'cinquante': 50, 'soixante': 60, 'cent': 100, 'cents': 100, 'mille': 1000,
};

DepenseVocale analyserPhrase(String phrase) {
  final texte = phrase.toLowerCase().replaceAll(',', '.');
  return DepenseVocale(
    categorie: _categorie(texte),
    montant: _montant(texte),
    litres: _litres(texte),
  );
}

String? _categorie(String texte) {
  final mots = texte.split(RegExp(r"[\s\-']+"));
  for (final entree in _motsCles.entries) {
    for (final cle in entree.value) {
      if (mots.any((mot) => mot.startsWith(cle))) return entree.key;
    }
  }
  return null;
}

double? _litres(String texte) {
  final m = RegExp(r'(\d+(\.\d+)?)\s*litre').firstMatch(texte);
  return m == null ? null : double.parse(m.group(1)!);
}

double? _montant(String texte) {
  // 1) chiffres suivis de "dinar"
  final avecDinar =
      RegExp(r'(\d+(\.\d+)?)\s*(dinar|dt|tnd)').firstMatch(texte);
  if (avecDinar != null) return double.parse(avecDinar.group(1)!);

  // 2) nombre écrit en lettres
  final lettres = _nombreEnLettres(texte);
  if (lettres != null) return lettres;

  // 3) premier chiffre qui n'est pas un nombre de litres
  final sansLitres =
      texte.replaceAll(RegExp(r'\d+(\.\d+)?\s*litres?'), '');
  final chiffre = RegExp(r'\d+(\.\d+)?').firstMatch(sansLitres);
  return chiffre == null ? null : double.parse(chiffre.group(0)!);
}

double? _nombreEnLettres(String texte) {
  var total = 0;
  var courant = 0;
  var trouve = false;

  for (final mot in texte.split(RegExp(r"[\s\-']+"))) {
    final n = _nombres[mot];
    if (n == null) {
      if (mot == 'et' && trouve) continue;
      // "une vidange" : un article seul n'est pas un montant
      if (trouve && total + courant > 1) break;
      total = 0;
      courant = 0;
      trouve = false;
      continue;
    }
    trouve = true;
    if (n == 1000) {
      total += (courant == 0 ? 1 : courant) * 1000;
      courant = 0;
    } else if (n == 100) {
      courant = (courant == 0 ? 1 : courant) * 100;
    } else if (n == 20 && courant % 100 == 4) {
      courant += 76; // quatre-vingt
    } else {
      courant += n;
    }
  }

  final valeur = total + courant;
  return (trouve && valeur > 1) ? valeur.toDouble() : null;
}