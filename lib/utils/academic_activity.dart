import '../models/assignment_model.dart';
import '../models/schedule_model.dart';

class AcademicActivity {
  const AcademicActivity({
    required this.title,
    required this.subtitle,
    required this.when,
    required this.isAssignment,
  });

  final String title;
  final String subtitle;
  final DateTime when;
  final bool isAssignment;
}

List<AcademicActivity> buildAcademicActivities({
  required List<AssignmentModel> assignments,
  required List<ScheduleModel> schedules,
  DateTime? now,
  int limit = 3,
}) {
  final reference = now ?? DateTime.now();
  final activities = <AcademicActivity>[
    for (final item in assignments)
      if (!item.isCompleted)
        AcademicActivity(
          title: item.title,
          subtitle: 'Tugas • ${item.course}',
          when: item.deadline,
          isAssignment: true,
        ),
    for (final item in schedules)
      AcademicActivity(
        title: item.course,
        subtitle: 'Jadwal • ${item.day} ${item.startTime}',
        when: _nextScheduleDate(item, reference),
        isAssignment: false,
      ),
  ]..sort((a, b) => a.when.compareTo(b.when));

  return activities.take(limit).toList(growable: false);
}

List<ScheduleModel> todaySchedules(
  List<ScheduleModel> schedules,
  DateTime now,
) =>
    _schedulesForDay(schedules, now.weekday);

List<ScheduleModel> tomorrowSchedules(
  List<ScheduleModel> schedules,
  DateTime now,
) =>
    _schedulesForDay(schedules, now.weekday % 7 + 1);

List<ScheduleModel> _schedulesForDay(
  List<ScheduleModel> schedules,
  int weekday,
) {
  final result = schedules
      .where((item) => _weekday(item.day) == weekday)
      .toList(growable: false);
  return [
    ...result
  ]..sort((a, b) => _parseTime(a.startTime).compareTo(_parseTime(b.startTime)));
}

String deadlineLabel(DateTime deadline, DateTime now) {
  final days = DateTime(deadline.year, deadline.month, deadline.day)
      .difference(DateTime(now.year, now.month, now.day))
      .inDays;
  if (days < 0) return 'Terlambat';
  if (days == 0) return 'Hari ini';
  if (days == 1) return 'Besok';
  return 'Dalam $days hari';
}

String scheduleStatus(ScheduleModel item, DateTime now) {
  if (_weekday(item.day) != now.weekday) return '';
  final current = now.hour * 60 + now.minute;
  final start = _parseTime(item.startTime);
  final end = _parseTime(item.endTime);
  if (current >= end) return 'Selesai';
  if (current >= start) return 'Berlangsung';
  return 'Berikutnya';
}

DateTime _nextScheduleDate(ScheduleModel item, DateTime now) {
  final targetWeekday = _weekday(item.day);
  final minutes = _parseTime(item.startTime);
  final todayStart = DateTime(now.year, now.month, now.day);
  var daysAhead = (targetWeekday - now.weekday) % 7;
  final candidate = todayStart.add(Duration(days: daysAhead));
  final result = candidate.add(Duration(minutes: minutes));

  if (result.isBefore(now)) daysAhead += 7;

  return todayStart
      .add(Duration(days: daysAhead))
      .add(Duration(minutes: minutes));
}

int _weekday(String day) => switch (day.toLowerCase()) {
      'senin' => DateTime.monday,
      'selasa' => DateTime.tuesday,
      'rabu' => DateTime.wednesday,
      'kamis' => DateTime.thursday,
      'jumat' || "jum'at" => DateTime.friday,
      'sabtu' => DateTime.saturday,
      'minggu' => DateTime.sunday,
      _ => DateTime.monday,
    };

int _parseTime(String value) {
  final parts = value.split(':');
  if (parts.length != 2) return 0;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || hour > 23 || minute > 59) return 0;
  return hour * 60 + minute;
}
