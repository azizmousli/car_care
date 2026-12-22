/// Réglages de la détection automatique des trajets (tous au même endroit).
abstract final class DrivingConfig {
  /// `true` pour tester à pied : démarrage dès 4 km/h, confirmation en 5 s.
  /// À remettre à `false` avant de valider.
  static const testMode = false;

  /// Vitesse à partir de laquelle on considère que l'on roule.
  static const double startSpeedKmh = testMode ? 4 : 15;

  /// Durée pendant laquelle la vitesse doit rester élevée avant de démarrer.
  static const Duration startConfirm = Duration(seconds: testMode ? 5 : 20);

  /// En dessous de cette vitesse, on considère que le véhicule est arrêté.
  static const double stopSpeedKmh = 3;

  /// Arrêt continu au bout duquel le trajet est terminé (embouteillages inclus).
  static const Duration stopIdle = Duration(minutes: 5);

  /// Fréquence d'enregistrement du trajet en cours dans la base.
  static const Duration saveInterval = Duration(seconds: 30);

  /// Un trajet automatique plus court que ça est supprimé (faux départ).
  static const double minAutoTripKm = 0.3;

  /// Positions GPS moins précises que ça (en mètres) sont ignorées.
  static const double maxAccuracyMeters = 40;

  /// Vitesses au-dessus sont considérées comme des erreurs GPS.
  static const double maxPlausibleSpeedKmh = 250;

  static const int distanceFilterMeters = 10;

  // ----- Score de conduite (indicatif) -----

  /// Rotation (rad/s) au-dessus de laquelle un virage/mouvement est « brusque ».
  static const double sharpTurnRadPerSec = 0.9;

  /// Accélération/freinage (m/s²) considéré comme brusque, mesuré via le GPS.
  static const double harshBrakeMs2 = 3;
  static const double harshAccelMs2 = 3;

  /// Deux événements du même type à moins de ce délai comptent pour un seul.
  static const Duration eventCooldown = Duration(seconds: 3);

  /// Vitesse au-dessus de laquelle on compte du temps en excès de vitesse.
  static const double overspeedKmh = 110;

  /// Les trajets plus courts sont évalués comme s'ils faisaient cette distance.
  static const double scoreMinKm = 5;

  /// Points retirés pour 10 km (un événement de chaque type) et pour un trajet
  /// entièrement passé au-dessus de la vitesse limite.
  static const double turnPenalty = 3;
  static const double brakePenalty = 4;
  static const double accelPenalty = 2;
  static const double overspeedPenalty = 40;
}
