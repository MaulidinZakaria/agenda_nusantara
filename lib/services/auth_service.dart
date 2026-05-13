// lib/services/auth_service.dart

import 'package:agenda_nusantara/models/result.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // ===== REGISTER =====
  Future<Result<User>> createUser(
    String username,
    String password,
  ) async {
    try {
      final dbClient = await _databaseHelper.db;

      final hashedPassword = BCrypt.hashpw(
        password,
        BCrypt.gensalt(),
      );

      final id = await dbClient.insert(
        'users',
        {
          'username': username,
          'password': hashedPassword,
        },
      );

      return Result(
        data: User(
          id: id,
          username: username,
        ),
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return const Result(
          error: 'Username sudah digunakan',
        );
      }

      return const Result(
        error: 'Terjadi kesalahan database',
      );
    } catch (e) {
      return const Result(
        error: 'Terjadi kesalahan',
      );
    }
  }

  // ===== LOGIN =====
  Future<User?> login(
    String username,
    String password,
  ) async {
    final dbClient = await _databaseHelper.db;

    final result = await dbClient.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (result.isEmpty) {
      return null;
    }

    final user = User.fromMap(result.first);

    final isValid = BCrypt.checkpw(
      password,
      user.password ?? '',
    );

    if (!isValid) {
      return null;
    }

    return User(
      id: user.id,
      username: user.username,
    );
  }

  // ===== GET USER =====
  Future<User?> getUser(
    int id,
  ) async {
    final dbClient = await _databaseHelper.db;

    final result = await dbClient.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return User.fromMap(
        result.first,
      );
    }

    return null;
  }

  // ===== CHECK PASSWORD =====
  Future<Result<bool>> checkCredentials(
    String username,
    String password,
  ) async {
    try {
      final dbClient = await _databaseHelper.db;

      final result = await dbClient.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (result.isEmpty) {
        return const Result(
          error: 'User tidak ditemukan',
        );
      }

      final user = User.fromMap(
        result.first,
      );

      final isValid = BCrypt.checkpw(
        password,
        user.password!,
      );

      if (!isValid) {
        return const Result(
          error: 'Password salah',
        );
      }

      return const Result(
        data: true,
      );
    } catch (e) {
      return const Result(
        error: 'Terjadi kesalahan',
      );
    }
  }

  // ===== UPDATE PASSWORD =====
  Future<Result<bool>> updateUserPassword(
    String username,
    String newPassword,
  ) async {
    try {
      final dbClient = await _databaseHelper.db;

      final hashedPassword = BCrypt.hashpw(
        newPassword,
        BCrypt.gensalt(),
      );

      final result = await dbClient.update(
        'users',
        {
          'password': hashedPassword,
        },
        where: 'username = ?',
        whereArgs: [username],
      );

      if (result > 0) {
        return const Result(
          data: true,
        );
      }

      return const Result(
        error: 'Gagal memperbarui password',
      );
    } catch (e) {
      return const Result(
        error: 'Terjadi kesalahan database',
      );
    }
  }
}
