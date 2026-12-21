import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import 'package:projet_flutter/core/database/app_database.dart';
import 'package:projet_flutter/core/session/app_session.dart';

class UserAccount {
  const UserAccount({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.email,
    required this.vehicleType,
    required this.vehicleBrand,
    required this.vehicleYear,
    required this.mileage,
  });

  final int id;
  final String lastName;
  final String firstName;
  final String email;
  final String vehicleType;
  final String vehicleBrand;
  final int vehicleYear;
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

abstract class AuthStore {
  UserAccount? get currentUser;

  Future<AuthOutcome> signUp({
    required String lastName,
    required String firstName,
    required String email,
    required String password,
    required String vehicleType,
    required String vehicleBrand,
    required int vehicleYear,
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
    required String vehicleBrand,
    required int vehicleYear,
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
        'vehicle_brand': vehicleBrand.trim(),
        'vehicle_year': vehicleYear,
        'mileage': mileage,
      });
      return AuthGranted(
        UserAccount(
          id: id,
          lastName: lastName.trim(),
          firstName: firstName.trim(),
          email: email.trim(),
          vehicleType: vehicleType,
          vehicleBrand: vehicleBrand.trim(),
          vehicleYear: vehicleYear,
          mileage: mileage,
        ),
      );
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
    AppSession.currentUserId = user.id;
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
    AppSession.currentUserId = user.id;
    return user;
  }

  UserAccount _userFromRow(Map<String, Object?> row) {
    return UserAccount(
      id: row['id']! as int,
      lastName: row['last_name']! as String,
      firstName: row['first_name']! as String,
      email: row['email']! as String,
      vehicleType: row['vehicle_type']! as String,
      vehicleBrand: row['vehicle_brand']! as String,
      vehicleYear: row['vehicle_year']! as int,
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
    final database = await AppDatabase.instance;
    return _repository = AuthRepository(database);
  }
}
