import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/schedule_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';
import '../services/schedule_sync_service.dart';
import '../utils/schedule_helpers.dart';

class ScheduleProvider extends ChangeNotifier {
  final _local = DatabaseService.instance;
  late final _syncService = ScheduleSyncService(local: _local, remote: FirestoreService());

  List<ScheduleModel> items = [];
  bool loading = false;
  bool syncing = false;
  int pendingCount = 0;
  String? syncError;

  String? _uid;
  Future<void>? _running;
  bool _runAgain = false;

  /// Tampilkan data lokal dulu (bisa offline), lalu sinkron di belakang layar.
  Future<void> load(String uid) async {
    if (_uid != uid) {
      // Ganti akun: jangan sampai jadwal akun sebelumnya ikut tampil.
      _uid = uid;
      items = [];
      pendingCount = 0;
      syncError = null;
    }
    loading = true;
    notifyListeners();
    try {
      await _reload();
    } finally {
      loading = false;
      notifyListeners();
    }
    unawaited(sync());
  }

  Future<void> save(ScheduleModel item) async {
    await _local.saveSchedule(item);
    await _reload();
    unawaited(sync());
  }

  Future<void> remove(ScheduleModel item) async {
    await _local.deleteSchedule(item.userId, item.id);
    await _reload();
    unawaited(sync());
  }

  /// Hanya satu sinkronisasi berjalan pada satu waktu.
  Future<void> sync() {
    if (_uid == null) return Future.value();
    if (_running != null) {
      _runAgain = true;
      return _running!;
    }
    return _running = _runSync();
  }

  Future<void> _runSync() async {
    syncing = true;
    notifyListeners();
    try {
      do {
        _runAgain = false;
        try {
          await _syncService.sync(_uid!);
          syncError = null;
        } catch (e) {
          debugPrint('Sinkronisasi jadwal gagal: $e');
          syncError = 'Belum tersambung ke cloud. Data aman di perangkat.';
        }
        await _reload();
      } while (_runAgain);
    } finally {
      syncing = false;
      _running = null;
      notifyListeners();
    }
  }

  Future<void> _reload() async {
    final uid = _uid;
    if (uid == null) return;
    final data = await _local.getSchedules(uid);
    final pending = await _local.getPendingChanges(uid);
    if (uid != _uid) return;
    items = sortSchedules(data);
    pendingCount = pending.length;
    notifyListeners();
  }
}