import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/assignment_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';

class AssignmentProvider extends ChangeNotifier {
  final _local = DatabaseService.instance; final _cloud = FirestoreService();
  List<AssignmentModel> items = []; bool loading = false;
  Future<void> load(String uid) async { loading = true; notifyListeners(); try { items = await _local.getAssignments(uid); } finally { loading = false; notifyListeners(); } }
  Future<void> save({AssignmentModel? old, required String uid, required String title, required String course, required String description, required DateTime deadline, String status = 'Belum Selesai'}) async {
    final item = AssignmentModel(id: old?.id ?? const Uuid().v4(), userId: uid, title: title, course: course, description: description, deadline: deadline, status: status);
    await _local.saveAssignment(item); try { await _cloud.saveAssignment(item); } catch (_) {} await load(uid);
  }
  Future<void> remove(String uid, String id) async { await _local.deleteAssignment(id); try { await _cloud.deleteAssignment(uid, id); } catch (_) {} await load(uid); }
}
