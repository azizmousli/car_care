import 'package:flutter/foundation.dart';

/// État partagé entre les modules (lecture seule pour la plupart des membres).
///
/// * `currentUserId`    → renseigné par le module auth (connexion / inscription).
/// * `currentVehicleId` → renseigné par le module véhicules (véhicule choisi).
///
/// Les autres modules LISENT ces valeurs, ils ne les modifient jamais.
/// En développement, `--dart-define=SEED_DEV_DATA=true` renseigne les deux
/// avec un utilisateur et un véhicule de test (voir `dev_seed.dart`).
abstract final class AppSession {
  static int? currentUserId;

  static final ValueNotifier<int?> currentVehicleId = ValueNotifier<int?>(null);
}
