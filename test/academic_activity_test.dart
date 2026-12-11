import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/models/assignment_model.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/utils/academic_activity.dart';

void main() {
  final now = DateTime(2026, 12, 11, 9); // Jumat

  test('mengurutkan tugas dan jadwal berdasarkan aktivitas terdekat', () {
    final activities = buildAcademicActivities(
      now: now,
      assignments: [
        AssignmentModel(
          id: 'a',
          userId: 'u1',
          title: 'Makalah',
          course: 'Sosiologi',
          description: '',
          deadline: DateTime(2026, 12, 12),
        ),
      ],
      schedules: [
        const ScheduleModel(
          id: 's',
          userId: 'u1',
          course: 'Pemrograman',
          lecturer: 'Dosen',
          day: 'Jumat',
          startTime: '10:00',
          endTime: '12:00',
          room: 'R1',
        ),
      ],
    );

    expect(activities.map((item) => item.title), ['Pemrograman', 'Makalah']);
  });

  test('tidak memasukkan tugas yang sudah selesai', () {
    final activities = buildAcademicActivities(
      now: now,
      assignments: [
        AssignmentModel(
          id: 'a',
          userId: 'u1',
          title: 'Selesai',
          course: 'Sosiologi',
          description: '',
          deadline: DateTime(2026, 12, 12),
          status: AssignmentModel.completedStatus,
        ),
      ],
      schedules: const [],
    );

    expect(activities, isEmpty);
  });

  test('memisahkan jadwal hari ini dan besok lalu mengurutkan jamnya', () {
    final schedules = [
      const ScheduleModel(
        id: 'late',
        userId: 'u1',
        course: 'Basis Data',
        lecturer: 'Dosen',
        day: 'Jumat',
        startTime: '13:00',
        endTime: '15:00',
        room: 'R2',
      ),
      const ScheduleModel(
        id: 'early',
        userId: 'u1',
        course: 'Pemrograman',
        lecturer: 'Dosen',
        day: 'Jumat',
        startTime: '08:00',
        endTime: '10:00',
        room: 'R1',
      ),
      const ScheduleModel(
        id: 'tomorrow',
        userId: 'u1',
        course: 'Jaringan',
        lecturer: 'Dosen',
        day: 'Sabtu',
        startTime: '09:00',
        endTime: '11:00',
        room: 'R3',
      ),
    ];

    expect(todaySchedules(schedules, now).map((item) => item.id),
        ['early', 'late']);
    expect(
        tomorrowSchedules(schedules, now).map((item) => item.id), ['tomorrow']);
  });

  test('menghasilkan label deadline relatif', () {
    expect(deadlineLabel(DateTime(2026, 12, 10), now), 'Terlambat');
    expect(deadlineLabel(DateTime(2026, 12, 11), now), 'Hari ini');
    expect(deadlineLabel(DateTime(2026, 12, 12), now), 'Besok');
    expect(deadlineLabel(DateTime(2026, 12, 14), now), 'Dalam 3 hari');
  });
}
