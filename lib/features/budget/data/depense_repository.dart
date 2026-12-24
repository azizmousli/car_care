import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/depense.dart';

class DepenseRepository {
  DepenseRepository._(this._db);

  final Database _db;
  static DepenseRepository? _instance;

  static Future<DepenseRepository> instance() async {
    final existing = _instance;
    if (existing != null) return existing;
    final path = p.join(await getDatabasesPath(), 'car_care_budget.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE depenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL,
            categorie TEXT NOT NULL,
            montant REAL NOT NULL,
            date TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            litres REAL,
            prix_litre REAL
          )
        ''');
      },
    );
    return _instance = DepenseRepository._(db);
  }

  // CREATE
  Future<int> create(Depense depense) {
    final map = depense.toMap()..remove('id');
    return _db.insert('depenses', map);
  }

  // READ : filtre par catégorie et période
  Future<List<Depense>> list({
    required int vehicleId,
    String? categorie,
    DateTime? du,
    DateTime? au,
  }) async {
    final where = <String>['vehicle_id = ?'];
    final args = <Object?>[vehicleId];
    if (categorie != null) {
      where.add('categorie = ?');
      args.add(categorie);
    }
    if (du != null) {
      where.add('date >= ?');
      args.add(DateTime(du.year, du.month, du.day).toIso8601String());
    }
    if (au != null) {
      where.add('date < ?');
      args.add(DateTime(au.year, au.month, au.day + 1).toIso8601String());
    }
    final rows = await _db.query(
      'depenses',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'date DESC',
    );
    return rows.map(Depense.fromMap).toList();
  }

  // UPDATE
  Future<int> update(Depense depense) {
    return _db.update(
      'depenses',
      depense.toMap(),
      where: 'id = ?',
      whereArgs: [depense.id],
    );
  }

  // DELETE
  Future<int> delete(int id) {
    return _db.delete('depenses', where: 'id = ?', whereArgs: [id]);
  }
}