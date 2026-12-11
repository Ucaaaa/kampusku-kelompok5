import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/assignment_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';

class AssignmentProvider extends ChangeNotifier {
  final _local = DatabaseService.instance;
  final _cloud = FirestoreService();
  List<AssignmentModel> items = [];
  bool loading = false;
  bool saving = false;
  bool deleting = false;
  String? error;
  StreamSubscription<List<AssignmentModel>>? _subscription;
  String? _uid;

  Future<void> load(String uid) async {
    if (_uid != uid) {
      await _subscription?.cancel();
      _subscription = null;
      _uid = uid;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _local.getAssignments(uid);
    } catch (_) {
      error = 'Tugas belum dapat dimuat.';
    } finally {
      loading = false;
      notifyListeners();
    }
    if (_uid == uid) _listen(uid);
  }

  void _listen(String uid) {
    if (_subscription != null) return;
    _subscription = _cloud.watchAssignments(uid).listen(
      (cloudItems) async {
        if (_uid != uid) return;
        try {
          await _local.replaceAssignments(uid, cloudItems);
          if (_uid != uid) return;
          items = [...cloudItems]
            ..sort((a, b) => a.deadline.compareTo(b.deadline));
          error = null;
          notifyListeners();
        } catch (_) {
          error = 'Tugas terbaru belum dapat disimpan di perangkat.';
          notifyListeners();
        }
      },
      onError: (_) {
        error = 'Tugas terbaru belum dapat dimuat dari cloud.';
        notifyListeners();
      },
    );
  }

  void reset() {
    final hadState = _subscription != null || _uid != null || items.isNotEmpty;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _uid = null;
    items = [];
    error = null;
    if (hadState) notifyListeners();
  }

  Future<bool> save(
      {AssignmentModel? old,
      required String uid,
      required String title,
      required String course,
      required String description,
      required DateTime deadline,
      String status = AssignmentModel.incompleteStatus}) async {
    saving = true;
    error = null;
    notifyListeners();
    final item = AssignmentModel(
        id: old?.id ?? const Uuid().v4(),
        userId: uid,
        title: title.trim(),
        course: course.trim(),
        description: description.trim(),
        deadline: deadline,
        status: status);
    try {
      await _local.saveAssignment(item);
      await _cloud.saveAssignment(item);
      await load(uid);
      return true;
    } catch (_) {
      error = 'Tugas gagal disimpan. Periksa koneksi lalu coba lagi.';
      notifyListeners();
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<bool> remove(String uid, String id) async {
    deleting = true;
    error = null;
    notifyListeners();
    try {
      await _local.deleteAssignment(id);
      await _cloud.deleteAssignment(uid, id);
      await load(uid);
      return true;
    } catch (_) {
      error = 'Tugas gagal dihapus. Coba lagi.';
      notifyListeners();
      return false;
    } finally {
      deleting = false;
      notifyListeners();
    }
  }

  Future<bool> toggleCompleted({
    required String uid,
    required AssignmentModel item,
  }) {
    return save(
      old: item,
      uid: uid,
      title: item.title,
      course: item.course,
      description: item.description,
      deadline: item.deadline,
      status: item.isCompleted
          ? AssignmentModel.incompleteStatus
          : AssignmentModel.completedStatus,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
