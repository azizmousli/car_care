/// Table `maintenance` — module Maintenance. Seul le propriétaire du module la modifie.
abstract final class MaintenanceTable {
  static const name = 'maintenance';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS maintenance (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL,
      type TEXT NOT NULL,
      date TEXT NOT NULL,
      km INTEGER,
      cost REAL,
      garage TEXT,
      description TEXT,
      FOREIGN KEY (vehicle_id) REFERENCES vehicle (id) ON DELETE CASCADE
    )
  ''';
}
