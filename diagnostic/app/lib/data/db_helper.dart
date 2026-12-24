import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/diagnostic.dart';
import '../models/maintenance.dart';
import '../models/vehicule.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._();
  DbHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _init();

  static const _tableVehicules = '''
    CREATE TABLE vehicules(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      marque TEXT NOT NULL,
      modele TEXT NOT NULL,
      annee INTEGER NOT NULL,
      immatriculation TEXT NOT NULL,
      kilometrage INTEGER NOT NULL,
      moteur TEXT DEFAULT '',
      carburant TEXT DEFAULT 'Essence',
      actif INTEGER NOT NULL DEFAULT 0
    )''';

  static const _tableMaintenances = '''
    CREATE TABLE maintenances(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehiculeId INTEGER NOT NULL,
      type TEXT NOT NULL,
      date TEXT NOT NULL,
      kilometrage INTEGER NOT NULL,
      cout REAL,
      garage TEXT DEFAULT '',
      remarque TEXT DEFAULT '',
      photoFacture TEXT,
      diagnosticId INTEGER,
      intervalleKm INTEGER DEFAULT 0,
      intervalleMois INTEGER DEFAULT 0
    )''';

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'carcare.db');
    return openDatabase(
      path,
      version: 4,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE diagnostics(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            voyant TEXT NOT NULL,
            photoPath TEXT,
            description TEXT,
            gravite TEXT NOT NULL,
            causeProbable TEXT,
            conseil TEXT,
            date TEXT NOT NULL,
            kilometrage INTEGER NOT NULL,
            etat TEXT NOT NULL DEFAULT 'actif',
            marque TEXT DEFAULT '',
            modele TEXT DEFAULT '',
            typeProbleme TEXT DEFAULT '',
            cout REAL,
            dateReparation TEXT,
            vehiculeId INTEGER
          )''');
        await db.execute(_tableVehicules);
        await db.execute(_tableMaintenances);
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute(
              "ALTER TABLE diagnostics ADD COLUMN marque TEXT DEFAULT ''");
          await db.execute(
              "ALTER TABLE diagnostics ADD COLUMN modele TEXT DEFAULT ''");
          await db.execute(
              "ALTER TABLE diagnostics ADD COLUMN typeProbleme TEXT DEFAULT ''");
          await db.execute('ALTER TABLE diagnostics ADD COLUMN cout REAL');
          await db.execute(
              'ALTER TABLE diagnostics ADD COLUMN dateReparation TEXT');
        }
        if (oldV < 3) {
          await db.execute(
              'ALTER TABLE diagnostics ADD COLUMN vehiculeId INTEGER');
          await db.execute(_tableVehicules);
        }
        if (oldV < 4) {
          await db.execute(_tableMaintenances);
        }
      },
    );
  }

  // ---------- Véhicules ----------
  Future<List<Vehicule>> vehicules() async {
    final rows = await (await db).query('vehicules', orderBy: 'id');
    return rows.map(Vehicule.fromMap).toList();
  }

  Future<Vehicule?> vehiculeActif() async {
    final rows =
        await (await db).query('vehicules', where: 'actif = 1', limit: 1);
    return rows.isEmpty ? null : Vehicule.fromMap(rows.first);
  }

  Future<Vehicule?> vehiculeParId(int id) async {
    final rows = await (await db)
        .query('vehicules', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Vehicule.fromMap(rows.first);
  }

  /// Cherche un véhicule par immatriculation (sans tenir compte de la casse).
  Future<Vehicule?> vehiculeParImmat(String immat) async {
    final rows = await (await db).query('vehicules',
        where: 'LOWER(immatriculation) = ?',
        whereArgs: [immat.trim().toLowerCase()],
        limit: 1);
    return rows.isEmpty ? null : Vehicule.fromMap(rows.first);
  }

  /// Vrai si l'immatriculation existe déjà (en ignorant le véhicule [sauf]).
  Future<bool> immatExiste(String immat, {int? sauf}) async {
    final rows = await (await db).query(
      'vehicules',
      where: sauf != null
          ? 'LOWER(immatriculation) = ? AND id != ?'
          : 'LOWER(immatriculation) = ?',
      whereArgs: [
        immat.trim().toLowerCase(),
        if (sauf != null) sauf,
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> ajouterVehicule(Vehicule v) async {
    await (await db).transaction((t) async {
      final premier = (await t.query('vehicules', limit: 1)).isEmpty;
      final id = await t
          .insert('vehicules', {...v.toMap(), 'actif': premier ? 1 : 0});
      // Les anciens diagnostics vont au premier véhicule ajouté
      if (premier) {
        await t.update('diagnostics', {'vehiculeId': id},
            where: 'vehiculeId IS NULL');
      }
    });
  }

  Future<void> modifierVehicule(Vehicule v) async {
    await (await db).update('vehicules', v.toMap(),
        where: 'id = ?', whereArgs: [v.id]);
  }

  Future<void> activerVehicule(int id) async {
    await (await db).transaction((t) async {
      await t.update('vehicules', {'actif': 0});
      await t.update('vehicules', {'actif': 1},
          where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Met à jour le kilométrage d'un véhicule seulement s'il augmente.
  Future<void> majKilometrage(int vehiculeId, int km) async {
    await (await db).rawUpdate(
      'UPDATE vehicules SET kilometrage = ? WHERE id = ? AND kilometrage < ?',
      [km, vehiculeId, km],
    );
  }

  Future<List<Diagnostic>> diagnosticsDuVehicule(int id) async {
    final rows = await (await db).query('diagnostics',
        where: 'vehiculeId = ?', whereArgs: [id], orderBy: 'date DESC');
    return rows.map(Diagnostic.fromMap).toList();
  }

  /// Supprime le véhicule, ses diagnostics et ses entretiens.
  Future<void> supprimerVehicule(int id) async {
    await (await db).transaction((t) async {
      await t.delete('diagnostics', where: 'vehiculeId = ?', whereArgs: [id]);
      await t.delete('maintenances', where: 'vehiculeId = ?', whereArgs: [id]);
      await t.delete('vehicules', where: 'id = ?', whereArgs: [id]);
      final actifs = await t.query('vehicules', where: 'actif = 1', limit: 1);
      if (actifs.isEmpty) {
        final reste = await t.query('vehicules', orderBy: 'id', limit: 1);
        if (reste.isNotEmpty) {
          await t.update('vehicules', {'actif': 1},
              where: 'id = ?', whereArgs: [reste.first['id']]);
        }
      }
    });
  }

  // ---------- Diagnostics ----------
  /// Ajoute un diagnostic au véhicule actif (ou sans véhicule s'il n'y en a pas).
  Future<int> insert(Diagnostic d) async {
    final actif = await vehiculeActif();
    final id = await (await db).insert('diagnostics', {
      ...d.toMap()..remove('id'),
      'vehiculeId': actif?.id,
    });
    if (actif != null) await majKilometrage(actif.id!, d.kilometrage);
    return id;
  }

  /// Ajoute un diagnostic à un véhicule précis (utilisé par la restauration).
  Future<int> insertPourVehicule(Diagnostic d, int vehiculeId) async {
    final id = await (await db).insert('diagnostics', {
      ...d.toMap()..remove('id'),
      'vehiculeId': vehiculeId,
    });
    await majKilometrage(vehiculeId, d.kilometrage);
    return id;
  }

  // READ (plus récents en premier, avec filtres facultatifs)
  Future<List<Diagnostic>> getAll({String? gravite, String? etat}) async {
    final actif = await vehiculeActif();
    final where = <String>[];
    final args = <Object>[];
    if (actif != null) {
      where.add('vehiculeId = ?');
      args.add(actif.id!);
    } else {
      // Aucun véhicule : seulement les diagnostics sans véhicule
      where.add('vehiculeId IS NULL');
    }
    if (gravite != null) {
      where.add('gravite = ?');
      args.add(gravite);
    }
    if (etat != null) {
      where.add('etat = ?');
      args.add(etat);
    }
    final rows = await (await db).query('diagnostics',
        where: where.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'date DESC');
    return rows.map(Diagnostic.fromMap).toList();
  }

  // UPDATE (vehiculeId n'est pas touché)
  Future<int> update(Diagnostic d) async {
    final n = await (await db)
        .update('diagnostics', d.toMap(), where: 'id = ?', whereArgs: [d.id]);
    final actif = await vehiculeActif();
    if (actif != null) await majKilometrage(actif.id!, d.kilometrage);
    return n;
  }

  // DELETE
  Future<int> delete(int id) async =>
      (await db).delete('diagnostics', where: 'id = ?', whereArgs: [id]);

  // ---------- Maintenances ----------
  Future<int> insertMaintenance(Maintenance m) async {
    final id =
        await (await db).insert('maintenances', m.toMap()..remove('id'));
    await majKilometrage(m.vehiculeId, m.kilometrage);
    return id;
  }

  Future<int> updateMaintenance(Maintenance m) async {
    final n = await (await db).update('maintenances', m.toMap(),
        where: 'id = ?', whereArgs: [m.id]);
    await majKilometrage(m.vehiculeId, m.kilometrage);
    return n;
  }

  Future<int> deleteMaintenance(int id) async =>
      (await db).delete('maintenances', where: 'id = ?', whereArgs: [id]);

  /// Plus récentes en premier.
  Future<List<Maintenance>> maintenancesDuVehicule(int vehiculeId) async {
    final rows = await (await db).query('maintenances',
        where: 'vehiculeId = ?',
        whereArgs: [vehiculeId],
        orderBy: 'date DESC, id DESC');
    return rows.map(Maintenance.fromMap).toList();
  }
}
