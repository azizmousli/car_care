import 'package:flutter_test/flutter_test.dart';

import 'package:projet_flutter/features/driving/services/driving_score.dart';

void main() {
  final t0 = DateTime(2026, 12, 23, 9);

  test('conduite calme = 100', () {
    final tracker = DrivingScoreTracker();
    tracker.onSpeed(50, t0);
    tracker.onSpeed(52, t0.add(const Duration(seconds: 3)));
    tracker.onGyro(0.2, t0);
    expect(
      tracker.score(distanceKm: 10, duration: const Duration(minutes: 15)),
      100,
    );
  });

  test('un freinage brusque retire des points', () {
    final tracker = DrivingScoreTracker();
    tracker.onSpeed(80, t0);
    tracker.onSpeed(30, t0.add(const Duration(seconds: 2)));
    expect(tracker.harshBrakes, 1);
    // 10 km => 1 événement par 10 km => -4 points.
    expect(
      tracker.score(distanceKm: 10, duration: const Duration(minutes: 15)),
      96,
    );
  });

  test('deux virages rapprochés comptent pour un seul', () {
    final tracker = DrivingScoreTracker();
    tracker.onGyro(1.5, t0);
    tracker.onGyro(1.6, t0.add(const Duration(seconds: 1)));
    expect(tracker.sharpTurns, 1);
    tracker.onGyro(1.5, t0.add(const Duration(seconds: 5)));
    expect(tracker.sharpTurns, 2);
  });

  test('le temps au-dessus de la limite pénalise', () {
    final tracker = DrivingScoreTracker();
    var time = t0;
    tracker.onSpeed(130, time);
    for (var i = 0; i < 10; i++) {
      time = time.add(const Duration(seconds: 3));
      tracker.onSpeed(130, time);
    }
    expect(tracker.overspeedSeconds, 30);
    // 30 s sur 30 s de trajet => -40 points.
    expect(
      tracker.score(distanceKm: 1, duration: const Duration(seconds: 30)),
      60,
    );
  });

  test('le score reste entre 0 et 100', () {
    final tracker = DrivingScoreTracker();
    var time = t0;
    for (var i = 0; i < 200; i++) {
      time = time.add(const Duration(seconds: 4));
      tracker.onGyro(2, time);
    }
    expect(
      tracker.score(distanceKm: 2, duration: const Duration(minutes: 10)),
      0,
    );
  });
}
