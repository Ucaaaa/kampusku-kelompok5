import '../models/schedule_model.dart';

/// Perubahan jadwal yang belum terkirim ke cloud.
class PendingChange {
  final int revision;
  final String id;
  final bool isDelete;

  const PendingChange({
    required this.revision,
    required this.id,
    required this.isDelete,
  });
}

/// Penyimpanan jadwal di perangkat (diimplementasikan dengan SQLite).
abstract class ScheduleLocalStore {
  Future<List<ScheduleModel>> getSchedules(String uid);
  Future<void> saveSchedule(ScheduleModel item);
  Future<void> deleteSchedule(String uid, String id);
  Future<List<PendingChange>> getPendingChanges(String uid);
  Future<void> completeChange(PendingChange change);
  Future<void> replaceFromCloud(String uid, List<ScheduleModel> items);
}

/// Penyimpanan jadwal di cloud (diimplementasikan dengan Firestore).
abstract class ScheduleRemoteStore {
  Future<void> saveSchedule(ScheduleModel item);
  Future<void> deleteSchedule(String uid, String id);
  Future<List<ScheduleModel>> fetchSchedules(String uid);
}