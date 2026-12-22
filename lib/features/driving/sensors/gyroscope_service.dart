import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// Gyroscope du téléphone (capteur du module Conduite).
class GyroscopeService {
  /// Vitesse de rotation totale en rad/s, environ 5 fois par seconde.
  /// Le flux émet une erreur si le téléphone n'a pas de gyroscope.
  Stream<double> angularSpeed() {
    return gyroscopeEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).map(
      (event) =>
          math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z),
    );
  }
}
