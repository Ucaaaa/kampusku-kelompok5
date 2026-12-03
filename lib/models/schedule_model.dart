class ScheduleModel {
  final String id, userId, course, lecturer, day, startTime, endTime, room, notes;
  const ScheduleModel({required this.id, required this.userId, required this.course, required this.lecturer, required this.day, required this.startTime, required this.endTime, required this.room, this.notes = ''});
  Map<String, dynamic> toMap() => {'id': id, 'userId': userId, 'course': course, 'lecturer': lecturer, 'day': day, 'startTime': startTime, 'endTime': endTime, 'room': room, 'notes': notes};
  factory ScheduleModel.fromMap(Map<String, dynamic> map) => ScheduleModel(id: map['id'] as String, userId: map['userId'] as String? ?? '', course: map['course'] as String? ?? '', lecturer: map['lecturer'] as String? ?? '', day: map['day'] as String? ?? 'Senin', startTime: map['startTime'] as String? ?? '08:00', endTime: map['endTime'] as String? ?? '09:00', room: map['room'] as String? ?? '', notes: map['notes'] as String? ?? '');
}
