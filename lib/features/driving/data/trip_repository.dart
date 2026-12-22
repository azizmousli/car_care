import 'package:sqflite/sqflite.dart';

import 'package:projet_flutter/core/database/app_database.dart';
import 'package:projet_flutter/features/driving/data/trip_table.dart';
import 'package:projet_flutter/features/driving/models/trip.dart';

/// Accès à la table `trip` : le CRUD complet du module Conduite.
///
/// Les écrans n'appellent jamais sqflite directement, uniquement ce
/// repository.
class TripRepository {
  /// [database] permet d'injecter une base de test ; par défaut la base
  /// partagée de l'application.
  TripRepository({Future<Database>? database}) : _database = database;

  final Future<Database>? _database;

  Future<Database> get _db => _database ?? AppDatabase.instance;

  /// Create : renvoie l'id du nouveau trajet.
  Future<int> create(Trip trip) async {
    final db = await _db;
    return db.insert(TripTable.name, trip.toMap());
  }

  /// Read : tous les trajets d'un véhicule, du plus récent au plus ancien.
  Future<List<Trip>> getAll(int vehicleId) async {
    final db = await _db;
    final rows = await db.query(
      TripTable.name,
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'start_date DESC',
    );
    return rows.map(Trip.fromMap).toList();
  }

  /// Read : un trajet par son id (null s'il n'existe pas).
  Future<Trip?> getById(int id) async {
    final db = await _db;
    final rows = await db.query(
      TripTable.name,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Trip.fromMap(rows.first);
  }

  /// Update : le trajet doit avoir un id. Renvoie le nombre de lignes modifiées.
  Future<int> update(Trip trip) async {
    final id = trip.id;
    if (id == null) {
      throw ArgumentError('Impossible de modifier un trajet sans id.');
    }
    final db = await _db;
    return db.update(
      TripTable.name,
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete : renvoie le nombre de lignes supprimées.
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete(TripTable.name, where: 'id = ?', whereArgs: [id]);
  }
}
