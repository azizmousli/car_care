/// Table `garage` — module Carte et garages. Seul le propriétaire du module la modifie.
abstract final class GarageTable {
  static const name = 'garage';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS garage (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      address TEXT,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      phone TEXT
    )
  ''';
}
