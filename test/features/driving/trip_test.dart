import 'package:flutter_test/flutter_test.dart';

import 'package:projet_flutter/features/driving/models/trip.dart';
import 'package:projet_flutter/features/driving/widgets/trip_formatters.dart';

void main() {
  group('Trip', () {
    test('toMap puis fromMap redonne le même trajet', () {
      final trip = Trip(
        id: 7,
        vehicleId: 3,
        startDate: DateTime(2026, 12, 21, 14, 5),
        distance: 12.5,
        duration: 1500,
        maxSpeed: 92,
        drivingScore: 84,
      );
      final copy = Trip.fromMap(trip.toMap());
      expect(copy.id, 7);
      expect(copy.vehicleId, 3);
      expect(copy.startDate, DateTime(2026, 12, 21, 14, 5));
      expect(copy.distance, 12.5);
      expect(copy.duration, 1500);
      expect(copy.maxSpeed, 92);
      expect(copy.drivingScore, 84);
    });

    test('les champs facultatifs peuvent être absents', () {
      final trip = Trip(
        vehicleId: 1,
        startDate: DateTime(2026, 1, 1),
        distance: 3,
        duration: 600,
      );
      expect(trip.toMap().containsKey('id'), isFalse);
      final copy = Trip.fromMap({...trip.toMap(), 'id': 1});
      expect(copy.maxSpeed, isNull);
      expect(copy.drivingScore, isNull);
    });

    test('vitesse moyenne', () {
      final trip = Trip(
        vehicleId: 1,
        startDate: DateTime(2026, 1, 1),
        distance: 30,
        duration: 1800,
      );
      expect(trip.averageSpeed, 60);
    });
  });

  group('formats', () {
    test('durée', () {
      expect(formatDuration(45), '45 s');
      expect(formatDuration(1500), '25 min');
      expect(formatDuration(3900), '1 h 05');
    });

    test('distance et date', () {
      expect(formatDistance(12.5), '12,5 km');
      expect(
        formatTripDate(DateTime(2026, 12, 21, 9, 5)),
        '21/12/2026 à 09:05',
      );
    });
  });
}
