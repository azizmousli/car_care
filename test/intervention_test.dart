import 'package:flutter_test/flutter_test.dart';

import '../lib/features/maintenance/models/intervention.dart';
import '../lib/features/maintenance/services/vibration_service.dart';

void main() {
  test('toMap puis fromMap garde toutes les valeurs', () {
    final original = Intervention(
      id: 1,
      vehicleId: 7,
      type: 'Vidange',
      date: DateTime(2026, 12, 15),
      mileage: 120000,
      garage: 'Garage Mohamed',
      cost: 180,
      notes: 'Huile + filtre',
      vibrationAvg: 0.42,
      vibrationPeak: 1.3,
    );

    final copy = Intervention.fromMap(original.toMap());

    expect(copy.id, 1);
    expect(copy.vehicleId, 7);
    expect(copy.type, 'Vidange');
    expect(copy.date, DateTime(2026, 12, 15));
    expect(copy.mileage, 120000);
    expect(copy.garage, 'Garage Mohamed');
    expect(copy.cost, 180);
    expect(copy.notes, 'Huile + filtre');
    expect(copy.vibrationAvg, 0.42);
    expect(copy.vibrationPeak, 1.3);
  });

  test('fromMap gere les valeurs absentes', () {
    final item = Intervention.fromMap({
      'id': 2,
      'vehicle_id': 1,
      'type': 'Pneus',
      'date': DateTime(2026, 1, 1).toIso8601String(),
      'mileage': 50000,
      'garage': null,
      'cost': null,
      'notes': null,
      'vibration_avg': null,
      'vibration_peak': null,
    });

    expect(item.garage, '');
    expect(item.cost, 0);
    expect(item.notes, '');
    expect(item.vibrationAvg, isNull);
    expect(item.vibrationPeak, isNull);
  });

  test('les types d\'entretien contiennent Vidange et Freins', () {
    expect(maintenanceTypes, containsAll(['Vidange', 'Freins']));
  });

  test('computeVibration: valeurs constantes donnent zero', () {
    final r = computeVibration([9.8, 9.8, 9.8, 9.8, 9.8, 9.8]);
    expect(r!.average, closeTo(0, 0.0001));
    expect(r.peak, closeTo(0, 0.0001));
  });

  test('computeVibration: calcule moyenne et pic', () {
    final r = computeVibration([10, 10, 10, 10, 14]);
    expect(r!.average, closeTo(1.28, 0.0001));
    expect(r.peak, closeTo(3.2, 0.0001));
  });

  test('computeVibration: pas assez de mesures', () {
    expect(computeVibration([1, 2, 3]), isNull);
  });
}
