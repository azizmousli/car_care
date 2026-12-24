import 'package:flutter_test/flutter_test.dart';
import 'package:projet_flutter/features/budget/models/depense.dart';

void main() {
  test('toMap puis fromMap garde les valeurs', () {
    final d = Depense(
      id: 1,
      vehicleId: 7,
      categorie: 'Carburant',
      montant: 40,
      date: DateTime(2026, 12, 24),
      litres: 16,
      prixLitre: 2.5,
    );
    final copie = Depense.fromMap(d.toMap());
    expect(copie.categorie, 'Carburant');
    expect(copie.montant, 40);
    expect(copie.date, d.date);
    expect(copie.litres, 16);
  });

  test('total des dépenses', () {
    final liste = [
      Depense(vehicleId: 1, categorie: 'Parking', montant: 3, date: DateTime(2026)),
      Depense(vehicleId: 1, categorie: 'Péage', montant: 2.5, date: DateTime(2026)),
    ];
    expect(totalDepenses(liste), 5.5);
  });
}