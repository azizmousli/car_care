import 'package:flutter_test/flutter_test.dart';
import 'package:projet_flutter/features/budget/services/voice_parser.dart';

void main() {
  test('nombre en lettres : carburant quarante dinars', () {
    final r = analyserPhrase('carburant quarante dinars');
    expect(r.categorie, 'Carburant');
    expect(r.montant, 40);
  });

  test('nombre en chiffres : carburant 40 dinars', () {
    final r = analyserPhrase('carburant 40 dinars');
    expect(r.montant, 40);
  });

  test('nombre composé : vidange cent vingt dinars', () {
    final r = analyserPhrase('vidange cent vingt dinars');
    expect(r.categorie, 'Entretien');
    expect(r.montant, 120);
  });

  test('quatre-vingts : péage quatre-vingts dinars', () {
    final r = analyserPhrase('péage quatre-vingts dinars');
    expect(r.categorie, 'Péage');
    expect(r.montant, 80);
  });

  test('litres et montant dans la même phrase', () {
    final r = analyserPhrase('essence 20 litres 50 dinars');
    expect(r.litres, 20);
    expect(r.montant, 50);
  });

  test('phrase sans dépense : rien à remplir', () {
    final r = analyserPhrase('bonjour');
    expect(r.categorie, isNull);
    expect(r.montant, isNull);
  });
}