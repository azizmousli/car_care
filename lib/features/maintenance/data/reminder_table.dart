/// Table `reminder` — module Maintenance (rappels). Seul le propriétaire du module la modifie.
abstract final class ReminderTable {
  static const name = 'reminder';

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS reminder (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      date TEXT,
      km INTEGER,
      status TEXT NOT NULL DEFAULT 'pending',
      FOREIGN KEY (vehicle_id) REFERENCES vehicle (id) ON DELETE CASCADE
    )
  ''';
}
