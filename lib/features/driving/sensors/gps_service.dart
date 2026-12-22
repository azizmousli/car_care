import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:projet_flutter/features/driving/services/driving_config.dart';

enum GpsStatus { ready, serviceDisabled, denied, deniedForever }

/// Accès au GPS : permissions + flux de positions qui continue en arrière-plan
/// grâce à un service de premier plan Android (notification permanente).
class GpsService {
  /// Vérifie que le GPS est allumé et la permission de localisation accordée.
  Future<GpsStatus> ensureLocationAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return GpsStatus.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return GpsStatus.deniedForever;
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      return GpsStatus.denied;
    }
    return GpsStatus.ready;
  }

  /// Comme [ensureLocationAccess], et demande aussi la permission de
  /// notification (Android 13+) pour le suivi en arrière-plan.
  Future<GpsStatus> ensureReady() async {
    final status = await ensureLocationAccess();
    if (status != GpsStatus.ready) {
      return status;
    }
    // Android 13+ : nécessaire pour afficher la notification du service.
    // Un refus ne bloque pas le suivi.
    await Permission.notification.request();
    return GpsStatus.ready;
  }

  /// Position approximative (suffit pour la météo). Peut lever une exception
  /// si aucune position n'est disponible.
  Future<Position> currentPosition() async {
    final known = await Geolocator.getLastKnownPosition();
    if (known != null) {
      return known;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Stream<Position> positions() {
    final LocationSettings settings =
        defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: DrivingConfig.distanceFilterMeters,
            intervalDuration: const Duration(seconds: 3),
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'Car Care',
              notificationText: 'Suivi de vos trajets actif',
              notificationChannelName: 'Suivi des trajets',
              enableWakeLock: true,
              setOngoing: true,
            ),
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: DrivingConfig.distanceFilterMeters,
          );
    return Geolocator.getPositionStream(locationSettings: settings);
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();
}
