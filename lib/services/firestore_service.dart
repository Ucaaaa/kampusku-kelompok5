import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/schedule_model.dart';
import '../models/assignment_model.dart';
import 'schedule_store.dart';

class FirestoreService implements ScheduleRemoteStore {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _collection(
          String uid, String name) =>
      _db.collection('users').doc(uid).collection(name);
  @override
  Future<void> saveSchedule(ScheduleModel item) =>
      _collection(item.userId, 'schedules').doc(item.id).set(item.toMap());
  @override
  Future<void> deleteSchedule(String uid, String id) =>
      _collection(uid, 'schedules').doc(id).delete();
  @override
  Future<List<ScheduleModel>> fetchSchedules(String uid) async {
    // Wajib dari server: cache yang belum lengkap bisa menghapus data lokal.
    final snapshot = await _collection(uid, 'schedules')
        .get(const GetOptions(source: Source.server));
    return snapshot.docs
        .map((doc) =>
            ScheduleModel.fromMap({...doc.data(), 'id': doc.id, 'userId': uid}))
        .toList();
  }

  Stream<List<ScheduleModel>> watchSchedules(String uid) =>
      _collection(uid, 'schedules').snapshots().map((snapshot) => snapshot.docs
          .map((doc) => ScheduleModel.fromMap(
              {...doc.data(), 'id': doc.id, 'userId': uid}))
          .toList());
  Future<void> saveAssignment(AssignmentModel item) =>
      _collection(item.userId, 'assignments').doc(item.id).set(item.toMap());
  Future<void> deleteAssignment(String uid, String id) =>
      _collection(uid, 'assignments').doc(id).delete();
  Stream<List<AssignmentModel>> watchAssignments(String uid) =>
      _collection(uid, 'assignments').snapshots().map((snapshot) => snapshot
          .docs
          .map((doc) => AssignmentModel.fromMap(
              {...doc.data(), 'id': doc.id, 'userId': uid}))
          .toList());
  Future<void> saveProfile(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
}
