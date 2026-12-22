import 'dart:math' as math;

import 'package:projet_flutter/features/driving/services/driving_config.dart';

/// Calcule un score de conduite INDICATIF (0-100) pendant un trajet.
///
/// Il compte les virages/mouvements brusques (gyroscope), les freinages et
/// accélérations brusques (variations de vitesse GPS) et le temps passé
/// au-dessus de [DrivingConfig.overspeedKmh]. Il ne remplace pas un
/// équipement professionnel (le CDC le précise).
class DrivingScoreTracker {
  int sharpTurns = 0;
  int harshBrakes = 0;
  int harshAccelerations = 0;
  double overspeedSeconds = 0;

  DateTime? _lastTurnAt;
  DateTime? _lastHarshAt;
  DateTime? _lastSpeedAt;
  double? _lastSpeedKmh;

  /// [angularSpeed] : vitesse de rotation totale du téléphone en rad/s.
  void onGyro(double angularSpeed, DateTime now) {
    if (angularSpeed < DrivingConfig.sharpTurnRadPerSec) {
      return;
    }
    final last = _lastTurnAt;
    if (last != null && now.difference(last) < DrivingConfig.eventCooldown) {
      return;
    }
    _lastTurnAt = now;
    sharpTurns++;
  }

  /// [speedKmh] : vitesse GPS à l'instant [now].
  void onSpeed(double speedKmh, DateTime now) {
    final lastAt = _lastSpeedAt;
    final lastSpeed = _lastSpeedKmh;
    _lastSpeedAt = now;
    _lastSpeedKmh = speedKmh;
    if (lastAt == null || lastSpeed == null) {
      return;
    }
    final dt = now.difference(lastAt).inMilliseconds / 1000;
    if (dt <= 0.5 || dt > 10) {
      return;
    }
    if (speedKmh > DrivingConfig.overspeedKmh) {
      overspeedSeconds += dt;
    }
    final last = _lastHarshAt;
    if (last != null && now.difference(last) < DrivingConfig.eventCooldown) {
      return;
    }
    final acceleration = (speedKmh - lastSpeed) / 3.6 / dt;
    if (acceleration <= -DrivingConfig.harshBrakeMs2) {
      harshBrakes++;
      _lastHarshAt = now;
    } else if (acceleration >= DrivingConfig.harshAccelMs2) {
      harshAccelerations++;
      _lastHarshAt = now;
    }
  }

  /// Score de 0 à 100 (100 = conduite calme).
  int score({required double distanceKm, required Duration duration}) {
    final km = math.max(distanceKm, DrivingConfig.scoreMinKm);
    final seconds = math.max(duration.inSeconds, 1);
    final per10Km = 10 / km;
    final overspeedShare = (overspeedSeconds / seconds).clamp(0.0, 1.0);
    final penalty =
        per10Km *
            (sharpTurns * DrivingConfig.turnPenalty +
                harshBrakes * DrivingConfig.brakePenalty +
                harshAccelerations * DrivingConfig.accelPenalty) +
        overspeedShare * DrivingConfig.overspeedPenalty;
    return math.min(100, math.max(0, (100 - penalty).round()));
  }
}
