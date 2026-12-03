import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/schedule_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final _local = DatabaseService.instance; final _cloud = FirestoreService();
  List<ScheduleModel> items = []; bool loading = false;
  Future<void> load(String uid) async { loading = true; notifyListeners(); try { items = await _local.getSchedules(uid); } finally { loading = false; notifyListeners(); } }
  Future<void> save({ScheduleModel? old, required String uid, required String course, required String lecturer, required String day, required String start, required String end, required String room, String notes = ''}) async {
    final item = ScheduleModel(id: old?.id ?? const Uuid().v4(), userId: uid, course: course, lecturer: lecturer, day: day, startTime: start, endTime: end, room: room, notes: notes);
    await _local.saveSchedule(item); try { await _cloud.saveSchedule(item); } catch (_) {} await load(uid);
  }
  Future<void> remove(String uid, String id) async { await _local.deleteSchedule(id); try { await _cloud.deleteSchedule(uid, id); } catch (_) {} await load(uid); }
}
