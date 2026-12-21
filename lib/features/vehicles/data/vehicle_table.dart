/// Table `vehicle` — module Véhicules. Seul le propriétaire du module la modifie.
abstract final class VehicleTable {
  static const name = 'vehicle';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS vehicle (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      year INTEGER,
      fuel_type TEXT,
      registration TEXT,
      current_km INTEGER NOT NULL DEFAULT 0,
      consumption REAL,
      image TEXT,
      FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
    )
  ''';
}
