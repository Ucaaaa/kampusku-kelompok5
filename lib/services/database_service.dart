import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/assignment_model.dart';
import '../models/schedule_model.dart';
import 'schedule_store.dart';

class DatabaseService implements ScheduleLocalStore {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  // Yang disimpan adalah Future-nya, agar database tidak dibuka dua kali.
  Future<Database>? _db;
  Future<Database> get database => _db ??= _open();

  static const _createPendingTable =
      'CREATE TABLE schedule_pending (revision INTEGER PRIMARY KEY AUTOINCREMENT, id TEXT UNIQUE, userId TEXT, action TEXT)';

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'kampusku.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE schedules (id TEXT PRIMARY KEY, userId TEXT, course TEXT, lecturer TEXT, day TEXT, startTime TEXT, endTime TEXT, room TEXT, notes TEXT)');
        await db.execute(
            'CREATE TABLE assignments (id TEXT PRIMARY KEY, userId TEXT, title TEXT, course TEXT, description TEXT, deadline TEXT, status TEXT)');
        await db.execute(_createPendingTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(_createPendingTable);
          // Jadwal lama mungkin belum pernah terkirim, jadi antrekan semua.
          await db.execute(
              "INSERT INTO schedule_pending (id, userId, action) SELECT id, userId, 'save' FROM schedules");
        }
      },
    );
  }

  // ---------- Jadwal ----------

  @override
  Future<List<ScheduleModel>> getSchedules(String uid) async {
    final db = await database;
    final rows =
        await db.query('schedules', where: 'userId = ?', whereArgs: [uid]);
    return rows.map(ScheduleModel.fromMap).toList();
  }

  @override
  Future<void> saveSchedule(ScheduleModel item) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('schedules', item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      await _queue(txn, item.userId, item.id, 'save');
    });
  }

  @override
  Future<void> deleteSchedule(String uid, String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('schedules',
          where: 'id = ? AND userId = ?', whereArgs: [id, uid]);
      await _queue(txn, uid, id, 'delete');
    });
  }

  Future<void> _queue(
      Transaction txn, String uid, String id, String action) async {
    await txn.insert(
      'schedule_pending',
      {'id': id, 'userId': uid, 'action': action},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<PendingChange>> getPendingChanges(String uid) async {
    final db = await database;
    final rows = await db.query('schedule_pending',
        where: 'userId = ?', whereArgs: [uid], orderBy: 'revision');
    return rows
        .map((row) => PendingChange(
              revision: row['revision'] as int,
              id: row['id'] as String,
              isDelete: row['action'] == 'delete',
            ))
        .toList();
  }

  @override
  Future<void> completeChange(PendingChange change) async {
    final db = await database;
    // Memakai revision: jika data diubah lagi saat dikirim, antrean barunya tetap ada.
    await db.delete('schedule_pending',
        where: 'revision = ?', whereArgs: [change.revision]);
  }

  @override
  Future<void> replaceFromCloud(String uid, List<ScheduleModel> items) async {
    final db = await database;
    await db.transaction((txn) async {
      final pending = await txn.query('schedule_pending',
          columns: ['id'], where: 'userId = ?', whereArgs: [uid]);
      final pendingIds = pending.map((row) => row['id'] as String).toSet();

      // Data yang masih menunggu dikirim tidak boleh tertimpa data cloud.
      await txn.delete('schedules',
          where: 'userId = ? AND id NOT IN (SELECT id FROM schedule_pending)',
          whereArgs: [uid]);
      for (final item in items) {
        if (pendingIds.contains(item.id)) continue;
        await txn.insert('schedules', item.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // ---------- Tugas ----------

  Future<void> saveAssignment(AssignmentModel item) async {
    final db = await database;
    await db.insert('assignments', item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<AssignmentModel>> getAssignments(String uid) async {
    final db = await database;
    final rows = await db.query('assignments',
        where: 'userId = ?', whereArgs: [uid], orderBy: 'deadline');
    return rows.map(AssignmentModel.fromMap).toList();
  }

  Future<void> replaceAssignments(
      String uid, List<AssignmentModel> items) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('assignments', where: 'userId = ?', whereArgs: [uid]);
      for (final item in items) {
        await txn.insert('assignments', item.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> deleteAssignment(String id) async {
    final db = await database;
    await db.delete('assignments', where: 'id = ?', whereArgs: [id]);
  }
}
