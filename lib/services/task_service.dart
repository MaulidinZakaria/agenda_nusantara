// lib/services/task_service.dart

import 'package:agenda_nusantara/models/result.dart';

import '../models/task.dart';
import 'database_helper.dart';

class TaskService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<Result<int>> insertTask(Task task) async {
    try {
      final dbClient = await _databaseHelper.db;

      final result = await dbClient.insert(
        'tasks',
        task.toMap(),
      );

      if (result > 0) {
        return Result(
          data: result,
        );
      }

      return const Result(
        error: 'Gagal menambahkan tugas',
      );
    } catch (e) {
      return const Result(
        error: 'Terjadi kesalahan database',
      );
    }
  }

  Future<List<Task>> getAllTasksByUser(int userId) async {
    final dbClient = await _databaseHelper.db;

    final List<Map<String, dynamic>> maps = await dbClient.query(
      'tasks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: '''
      is_completed ASC,
      due_date ASC
    ''',
    );

    return List.generate(
      maps.length,
      (i) => Task.fromMap(maps[i]),
    );
  }

  Future<Result<int>> updateTask(Task task) async {
    try {
      final dbClient = await _databaseHelper.db;

      final result = await dbClient.update(
        'tasks',
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );

      if (result > 0) {
        return Result(
          data: result,
        );
      }

      return const Result(
        error: 'Tugas tidak ditemukan',
      );
    } catch (e) {
      return const Result(
        error: 'Gagal memperbarui tugas',
      );
    }
  }

  Future<Result<bool>> deleteTask(int id) async {
    try {
      final dbClient = await _databaseHelper.db;

      final result = await dbClient.delete(
        'tasks',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result > 0) {
        return const Result(
          data: true,
        );
      }

      return const Result(
        error: 'Tugas tidak ditemukan',
      );
    } catch (e) {
      return const Result(
        error: 'Gagal menghapus tugas',
      );
    }
  }
}
