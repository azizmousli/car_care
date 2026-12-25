import 'package:projet_flutter/core/database/app_database.dart';
import 'package:projet_flutter/core/session/app_session.dart';

/// Garantit qu'un véhicule est sélectionné, même si le module Véhicules n'est
/// pas (encore) en place.
///
/// À la première utilisation, crée un véhicule à partir des informations
/// saisies à l'inscription (type, marque, année, kilométrage) et le place dans
/// [AppSession.currentVehicleId]. Ne fait rien si un véhicule est déjà
/// sélectionné : le module Véhicules garde la main dès qu'il existe.
abstract final class DefaultVehicle {
  /// Renvoie l'id du véhicule sélectionné, ou null si personne n'est connecté.
  static Future<int?> ensure() async {
    final current = AppSession.currentVehicleId.value;
    if (current != null) {
      return current;
    }
    final userId = AppSession.currentUserId;
    if (userId == null) {
      return null;
    }
    final db = await AppDatabase.instance;
    final existing = await db.query(
      'vehicle',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id',
      limit: 1,
    );
    final int id;
    if (existing.isNotEmpty) {
      id = existing.first['id']! as int;
    } else {
      final users = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (users.isEmpty) {
        return null;
      }
      final user = users.first;
      id = await db.insert('vehicle', {
        'user_id': userId,
        'brand': user['vehicle_brand'],
        'model': user['vehicle_type'],
        'year': user['vehicle_year'],
        'current_km': user['mileage'],
      });
    }
    AppSession.currentVehicleId.value = id;
    return id;
  }
}
