/// Tables du module auth (tâche 1). Seul le propriétaire du module les modifie.
///
/// `schemaVersion` est le numéro de version de la base SQLite. Il n'est
/// augmenté que lorsque la table `users` ou `session` change (avec une
/// migration dans `auth_migrations.dart`). Les autres modules n'ont jamais
/// besoin de le toucher : leurs tables sont créées avec `IF NOT EXISTS`.
abstract final class UsersTable {
  static const schemaVersion = 3;

  static const createSql = '''
    CREATE TABLE IF NOT EXISTS users (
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
  ''';
}

abstract final class SessionTable {
  static const createSql = '''
    CREATE TABLE IF NOT EXISTS session (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      user_id INTEGER NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
    )
  ''';
}
