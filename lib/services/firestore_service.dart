import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/schedule_model.dart';
import '../models/assignment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _collection(String uid, String name) => _db.collection('users').doc(uid).collection(name);
  Future<void> saveSchedule(ScheduleModel item) => _collection(item.userId, 'schedules').doc(item.id).set(item.toMap());
  Future<void> deleteSchedule(String uid, String id) => _collection(uid, 'schedules').doc(id).delete();
  Future<void> saveAssignment(AssignmentModel item) => _collection(item.userId, 'assignments').doc(item.id).set(item.toMap());
  Future<void> deleteAssignment(String uid, String id) => _collection(uid, 'assignments').doc(id).delete();
  Future<void> saveProfile(String uid, Map<String, dynamic> data) => _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
}
