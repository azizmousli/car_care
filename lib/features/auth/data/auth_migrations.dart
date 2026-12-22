import 'package:sqflite/sqflite.dart';

/// Migrations des tables `users` et `session` (code du module auth).
abstract final class AuthMigrations {
  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
      await _rebuildUsers(db);
    }
  }

  /// Ancienne table : `vehicle_series` restait NOT NULL et bloquait l'insertion.
  static Future<void> _rebuildUsers(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(users)');
    final names = columns.map((row) => row['name']).toSet();
    final brandSql = names.contains('vehicle_brand')
        ? "COALESCE(NULLIF(vehicle_brand, ''), ${names.contains('vehicle_series') ? 'vehicle_series' : "''"})"
        : (names.contains('vehicle_series') ? 'vehicle_series' : "''");
    final yearSql = names.contains('vehicle_year')
        ? 'COALESCE(vehicle_year, 0)'
        : '0';

    final sessions = await _rowsIfTableExists(db, 'session');
    await db.execute('DROP TABLE IF EXISTS session');

    await db.execute('''
      CREATE TABLE users_next (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        last_name TEXT NOT NULL,
        first_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        vehicle_type TEXT NOT NULL,
        vehicle_brand TEXT NOT NULL,
        vehicle_year INTEGER NOT NULL,
        mileage INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      INSERT INTO users_next (
        id, last_name, first_name, email, password_hash, salt,
        vehicle_type, vehicle_brand, vehicle_year, mileage
      )
      SELECT
        id, last_name, first_name, email, password_hash, salt,
        vehicle_type, $brandSql, $yearSql, mileage
      FROM users
    ''');
    await db.execute('DROP TABLE users');
    await db.execute('ALTER TABLE users_next RENAME TO users');

    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    for (final row in sessions) {
      await db.insert('session', {'id': row['id'], 'user_id': row['user_id']});
    }
  }

  static Future<List<Map<String, Object?>>> _rowsIfTableExists(
    Database db,
    String table,
  ) async {
    final found = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      [table],
    );
    if (found.isEmpty) {
      return const [];
    }
    return db.query(table);
  }
}
