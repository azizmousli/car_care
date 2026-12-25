/// Table `expense` — module Carburant (dépenses). Seul le propriétaire du module la modifie.
abstract final class ExpenseTable {
  static const name = 'expense';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS expense (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL,
      category TEXT NOT NULL,
      amount REAL NOT NULL,
      date TEXT NOT NULL,
      description TEXT,
      FOREIGN KEY (vehicle_id) REFERENCES vehicle (id) ON DELETE CASCADE
    )
  ''';
}
