import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:projet_flutter/core/database/dev_seed.dart';
import 'package:projet_flutter/features/auth/data/auth_migrations.dart';
import 'package:projet_flutter/features/auth/data/auth_tables.dart';
import 'package:projet_flutter/features/driving/data/trip_table.dart';
import 'package:projet_flutter/features/fuel/data/expense_table.dart';
import 'package:projet_flutter/features/fuel/data/fuel_table.dart';
import 'package:projet_flutter/features/maintenance/data/maintenance_table.dart';
import 'package:projet_flutter/features/maintenance/data/reminder_table.dart';
import 'package:projet_flutter/features/maps/data/garage_table.dart';
import 'package:projet_flutter/features/vehicles/data/vehicle_table.dart';

/// Une seule base SQLite (`car_care.db`) pour toute l'application.
///
/// Chaque module écrit le SQL de SES tables dans SON dossier
/// (`features/<module>/data/<table>_table.dart`). Ce fichier ne fait que les
/// assembler : il est figé après la mise en place de la structure.
///
/// * Les tables des modules sont créées avec `CREATE TABLE IF NOT EXISTS` à
///   chaque ouverture : ajouter une table ne demande aucun numéro de version.
/// * Le numéro de version et les migrations ne concernent que `users` et
///   `session` (module auth, voir `auth_tables.dart` / `auth_migrations.dart`).
/// * ⚠️ Si vous MODIFIEZ les colonnes d'une table existante d'un autre module
///   (phase de développement uniquement) : désinstallez l'app du téléphone ou
///   effacez ses données pour recréer la base.
class AppDatabase {
  static const _fileName = 'car_care.db';

  /// Ordre important : les tables référencées (`users`, `vehicle`) d'abord.
  static const _schema = <String>[
    UsersTable.createSql,
    SessionTable.createSql,
    VehicleTable.createSql,
    MaintenanceTable.createSql,
    ReminderTable.createSql,
    FuelTable.createSql,
    ExpenseTable.createSql,
    GarageTable.createSql,
    TripTable.createSql,
  ];

  static Future<Database>? _instance;

  /// Connexion partagée : à utiliser partout dans l'application.
  static Future<Database> get instance => _instance ??= _openAndSeed();

  /// Ouvre une connexion neuve (utile pour les tests avec `path: inMemoryDatabasePath`).
  static Future<Database> open({String? path}) async {
    final resolved = path ?? p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      resolved,
      version: UsersTable.schemaVersion,
      onCreate: (db, version) async {
        await db.execute(UsersTable.createSql);
        await db.execute(SessionTable.createSql);
      },
      onUpgrade: AuthMigrations.upgrade,
      onOpen: (db) async {
        // Après création / migration : les clés étrangères sont activées ici
        // pour que les migrations (DROP TABLE users...) ne déclenchent pas de
        // suppressions en cascade.
        await db.execute('PRAGMA foreign_keys = ON');
        for (final sql in _schema) {
          await db.execute(sql);
        }
      },
    );
  }

  static Future<Database> _openAndSeed() async {
    final db = await open();
    if (DevSeed.enabled) {
      await DevSeed.run(db);
    }
    return db;
  }
}
