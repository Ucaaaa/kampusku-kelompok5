import '../utils/date_helpers.dart';

class AssignmentModel {
  static const incompleteStatus = 'Belum Selesai';
  static const completedStatus = 'Selesai';

  final String id, userId, title, course, description, status;
  final DateTime deadline;
  const AssignmentModel(
      {required this.id,
      required this.userId,
      required this.title,
      required this.course,
      required this.description,
      required this.deadline,
      this.status = incompleteStatus});

  bool get isCompleted => status == completedStatus;
  bool get isOverdue => !isCompleted && isOverdueDate(deadline);
  String get displayStatus => isCompleted
      ? completedStatus
      : (isOverdue ? 'Terlambat' : incompleteStatus);

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'course': course,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'status': status
      };

  factory AssignmentModel.fromMap(Map<String, dynamic> map) => AssignmentModel(
      id: map['id'] as String,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      course: map['course'] as String? ?? '',
      description: map['description'] as String? ?? '',
      deadline: DateTime.tryParse(map['deadline']?.toString() ?? '') ??
          DateTime.now(),
      status: map['status'] as String? ?? incompleteStatus);
}

bool isOverdueDate(DateTime deadline) => isOverdue(deadline);
