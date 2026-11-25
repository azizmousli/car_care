import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class UserAccount {
  const UserAccount({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.email,
    required this.vehicleType,
    required this.vehicleSeries,
    required this.mileage,
  });

  final int id;
  final String lastName;
  final String firstName;
  final String email;
  final String vehicleType;
  final String vehicleSeries;
  final int mileage;

  String get fullName => '$firstName $lastName';
}

sealed class AuthOutcome {
  const AuthOutcome();
}

class AuthGranted extends AuthOutcome {
  const AuthGranted(this.user);

  final UserAccount user;
}

class AuthDenied extends AuthOutcome {
  const AuthDenied(this.message);

  final String message;
}

class PasswordHasher {
  static String newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }
}

class AppDatabase {
  static Future<Database> open({String? path}) async {
    final resolved = path ?? p.join(await getDatabasesPath(), 'car_care.db');
    return openDatabase(resolved, version: 1, onCreate: _create);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        last_name TEXT NOT NULL,
        first_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        vehicle_type TEXT NOT NULL,
        vehicle_series TEXT NOT NULL,
        mileage INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }
}

abstract class AuthStore {
  UserAccount? get currentUser;

  Future<AuthOutcome> signUp({
    required String lastName,
    required String firstName,
    required String email,
    required String password,
    required String vehicleType,
    required String vehicleSeries,
    required int mileage,
  });

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
    required bool remember,
  });

  Future<UserAccount?> rememberedUser();
}

class AuthRepository implements AuthStore {
  AuthRepository(this._db);

  final Database _db;
  UserAccount? currentUser;

  Future<AuthOutcome> signUp({
    required String lastName,
    required String firstName,
    required String email,
    required String password,
    required String vehicleType,
    required String vehicleSeries,
    required int mileage,
  }) async {
    final salt = PasswordHasher.newSalt();
    try {
      final id = await _db.insert('users', {
        'last_name': lastName.trim(),
        'first_name': firstName.trim(),
        'email': email.trim(),
        'password_hash': PasswordHasher.hash(password, salt),
        'salt': salt,
        'vehicle_type': vehicleType,
        'vehicle_series': vehicleSeries.trim(),
        'mileage': mileage,
      });
      final user = UserAccount(
        id: id,
        lastName: lastName.trim(),
        firstName: firstName.trim(),
        email: email.trim(),
        vehicleType: vehicleType,
        vehicleSeries: vehicleSeries.trim(),
        mileage: mileage,
      );
      currentUser = user;
      return AuthGranted(user);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return const AuthDenied('Un compte existe déjà avec cet email.');
      }
      rethrow;
    }
  }

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final rows = await _db.query(
      'users',
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return const AuthDenied('Email ou mot de passe incorrect.');
    }
    final row = rows.first;
    final salt = row['salt']! as String;
    final expected = row['password_hash']! as String;
    if (PasswordHasher.hash(password, salt) != expected) {
      return const AuthDenied('Email ou mot de passe incorrect.');
    }
    final user = _userFromRow(row);
    currentUser = user;
    if (remember) {
      await _db.insert('session', {
        'id': 1,
        'user_id': user.id,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await _db.delete('session');
    }
    return AuthGranted(user);
  }

  Future<UserAccount?> rememberedUser() async {
    final rows = await _db.rawQuery('''
      SELECT users.*
      FROM session
      JOIN users ON users.id = session.user_id
      WHERE session.id = 1
    ''');
    if (rows.isEmpty) {
      return null;
    }
    final user = _userFromRow(rows.first);
    currentUser = user;
    return user;
  }

  UserAccount _userFromRow(Map<String, Object?> row) {
    return UserAccount(
      id: row['id']! as int,
      lastName: row['last_name']! as String,
      firstName: row['first_name']! as String,
      email: row['email']! as String,
      vehicleType: row['vehicle_type']! as String,
      vehicleSeries: row['vehicle_series']! as String,
      mileage: row['mileage']! as int,
    );
  }
}

class Auth {
  static AuthStore Function()? repositoryOverride;
  static AuthRepository? _repository;
  static Future<AuthStore>? _opening;

  static Future<AuthStore> get repository {
    final override = repositoryOverride;
    if (override != null) {
      return Future<AuthStore>.value(override());
    }
    return _opening ??= _open();
  }

  static Future<AuthStore> _open() async {
    final database = await AppDatabase.open();
    return _repository = AuthRepository(database);
  }
}
