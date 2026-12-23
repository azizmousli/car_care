import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/intervention.dart';

class MaintenanceRepository {
  MaintenanceRepository._(this._db);

  final Database _db;
  static MaintenanceRepository? _instance;

  static Future<MaintenanceRepository> instance() async {
    final existing = _instance;
    if (existing != null) return existing;
    final path = p.join(await getDatabasesPath(), 'car_care_maintenance.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE interventions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL,
            type TEXT NOT NULL,
            date TEXT NOT NULL,
            mileage INTEGER NOT NULL,
            garage TEXT NOT NULL DEFAULT '',
            cost REAL NOT NULL DEFAULT 0,
            notes TEXT NOT NULL DEFAULT '',
            vibration_avg REAL,
            vibration_peak REAL
          )
        ''');
      },
    );
    return _instance = MaintenanceRepository._(db);
  }

  Future<int> create(Intervention intervention) {
    final map = intervention.toMap()..remove('id');
    return _db.insert('interventions', map);
  }

  Future<List<Intervention>> list({
    required int vehicleId,
    String? type,
    DateTime? from,
    DateTime? to,
  }) async {
    final where = <String>['vehicle_id = ?'];
    final args = <Object?>[vehicleId];
    if (type != null) {
      where.add('type = ?');
      args.add(type);
    }
    if (from != null) {
      where.add('date >= ?');
      args.add(DateTime(from.year, from.month, from.day).toIso8601String());
    }
    if (to != null) {
      where.add('date <= ?');
      args.add(
        DateTime(to.year, to.month, to.day, 23, 59, 59).toIso8601String(),
      );
    }
    final rows = await _db.query(
      'interventions',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'date DESC',
    );
    return rows.map(Intervention.fromMap).toList();
  }

  Future<Intervention?> getById(int id) async {
    final rows = await _db.query(
      'interventions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Intervention.fromMap(rows.first);
  }

  Future<int> update(Intervention intervention) {
    return _db.update(
      'interventions',
      intervention.toMap(),
      where: 'id = ?',
      whereArgs: [intervention.id],
    );
  }

  Future<int> delete(int id) {
    return _db.delete('interventions', where: 'id = ?', whereArgs: [id]);
  }
}
