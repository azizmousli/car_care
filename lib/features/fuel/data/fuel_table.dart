/// Table `fuel` — module Carburant. Seul le propriétaire du module la modifie.
abstract final class FuelTable {
  static const name = 'fuel';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS fuel (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL,
      date TEXT NOT NULL,
      km INTEGER,
      liters REAL NOT NULL,
      price_per_liter REAL NOT NULL,
      total REAL NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES vehicle (id) ON DELETE CASCADE
    )
  ''';
}
