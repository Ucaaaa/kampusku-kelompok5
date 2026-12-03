import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/schedule_model.dart';
import '../models/assignment_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();
  Database? _db;
  Future<Database> get database async => _db ??= await _open();
  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'kampusku.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE schedules (id TEXT PRIMARY KEY, userId TEXT, course TEXT, lecturer TEXT, day TEXT, startTime TEXT, endTime TEXT, room TEXT, notes TEXT)');
      await db.execute('CREATE TABLE assignments (id TEXT PRIMARY KEY, userId TEXT, title TEXT, course TEXT, description TEXT, deadline TEXT, status TEXT)');
    });
  }
  Future<void> saveSchedule(ScheduleModel item) async { final db = await database; await db.insert('schedules', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<List<ScheduleModel>> getSchedules(String uid) async { final db = await database; final rows = await db.query('schedules', where: 'userId = ?', whereArgs: [uid], orderBy: 'day, startTime'); return rows.map(ScheduleModel.fromMap).toList(); }
  Future<void> deleteSchedule(String id) async { final db = await database; await db.delete('schedules', where: 'id = ?', whereArgs: [id]); }
  Future<void> saveAssignment(AssignmentModel item) async { final db = await database; await db.insert('assignments', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<List<AssignmentModel>> getAssignments(String uid) async { final db = await database; final rows = await db.query('assignments', where: 'userId = ?', whereArgs: [uid], orderBy: 'deadline'); return rows.map(AssignmentModel.fromMap).toList(); }
  Future<void> deleteAssignment(String id) async { final db = await database; await db.delete('assignments', where: 'id = ?', whereArgs: [id]); }
}
