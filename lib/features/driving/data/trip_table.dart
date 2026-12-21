/// Table `trip` — module Conduite et météo (durée en secondes). Seul le propriétaire du module la modifie.
abstract final class TripTable {
  static const name = 'trip';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS trip (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL,
      start_date TEXT NOT NULL,
      distance REAL NOT NULL DEFAULT 0,
      duration INTEGER NOT NULL DEFAULT 0,
      max_speed REAL,
      driving_score INTEGER,
      FOREIGN KEY (vehicle_id) REFERENCES vehicle (id) ON DELETE CASCADE
    )
  ''';
}
