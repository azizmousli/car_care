import 'package:sqflite/sqflite.dart';

import 'package:projet_flutter/core/session/app_session.dart';

/// Données de test pour travailler sans attendre les autres modules.
///
/// Activé uniquement avec `--dart-define=SEED_DEV_DATA=true`
/// (configuration « Dev » dans `.vscode/launch.json`).
/// Crée (si absent) un utilisateur de test + un véhicule de test et les
/// place dans [AppSession]. Ne s'exécute jamais en usage normal.
abstract final class DevSeed {
  static const enabled = bool.fromEnvironment('SEED_DEV_DATA');

  static Future<void> run(Database db) async {
    final users = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['dev@carcare.local'],
      limit: 1,
    );
    final int userId;
    if (users.isEmpty) {
      userId = await db.insert('users', {
        'last_name': 'Dev',
        'first_name': 'Test',
        'email': 'dev@carcare.local',
        'password_hash': 'dev-only',
        'salt': 'dev-only',
        'vehicle_type': 'Berline',
        'vehicle_brand': 'Peugeot',
        'vehicle_year': 2019,
        'mileage': 50000,
      });
    } else {
      userId = users.first['id']! as int;
    }

    final vehicles = await db.query(
      'vehicle',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    final int vehicleId;
    if (vehicles.isEmpty) {
      vehicleId = await db.insert('vehicle', {
        'user_id': userId,
        'brand': 'Peugeot',
        'model': '308',
        'year': 2019,
        'fuel_type': 'Diesel',
        'registration': '123 TUN 4567',
        'current_km': 50000,
      });
    } else {
      vehicleId = vehicles.first['id']! as int;
    }

    AppSession.currentUserId = userId;
    AppSession.currentVehicleId.value = vehicleId;
  }
}
