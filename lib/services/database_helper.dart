// lib/services/database_helper.dart

import 'dart:async';

import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;

    _db = await _initDb();

    return _db!;
  }

  Future<Database> _initDb() async {
    final databasesPath = await getDatabasesPath();

    final path = join(
      databasesPath,
      'agenda.db',
    );

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  FutureOr<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL
    )
  ''');

    // Seed default user
    await db.insert(
      'users',
      {
        'username': 'user',
        'password': BCrypt.hashpw(
          'user',
          BCrypt.gensalt(),
        ),
      },
    );

    await db.execute('''
    CREATE TABLE tasks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,

      user_id INTEGER NOT NULL,

      title TEXT NOT NULL,
      description TEXT,
      due_date TEXT,
      completed_date TEXT,
      category TEXT,

      is_completed INTEGER NOT NULL DEFAULT 0,

      FOREIGN KEY (user_id)
        REFERENCES users(id)
    )
  ''');

    // ===== Seeder Tasks =====

    await db.insert(
      'tasks',
      {
        'user_id': 1,
        'title': 'Mengerjakan Laporan PKL',
        'description': 'Menyelesaikan revisi BAB 3 laporan',
        'due_date': '2026-05-10',
        'completed_date': '2026-05-09',
        'category': 'Penting',
        'is_completed': 1,
      },
    );

    await db.insert(
      'tasks',
      {
        'user_id': 1,
        'title': 'Meeting Tim Skripsi',
        'description': 'Diskusi model klasifikasi',
        'due_date': '2026-05-15',
        'completed_date': null,
        'category': 'Penting',
        'is_completed': 0,
      },
    );

    await db.insert(
      'tasks',
      {
        'user_id': 1,
        'title': 'Belajar Flutter Notification',
        'description': 'Implementasi local notification',
        'due_date': '2026-05-16',
        'completed_date': null,
        'category': 'Biasa',
        'is_completed': 0,
      },
    );
  }
}
