import '../models/schedule_model.dart';
import 'constants.dart' show weekDays;

/// Mengubah teks "HH:mm" menjadi jumlah menit. Null jika formatnya salah.
int? parseMinutes(String value) {
  final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(value);
  if (match == null) return null;
  return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
}

/// Mengurutkan jadwal Senin sampai Minggu, lalu berdasarkan jam mulai.
List<ScheduleModel> sortSchedules(Iterable<ScheduleModel> items) {
  return items.toList()
    ..sort((a, b) {
      final byDay = weekDays.indexOf(a.day).compareTo(weekDays.indexOf(b.day));
      return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
    });
}

/// Mencari jadwal lain yang waktunya bentrok dengan [candidate].
ScheduleModel? findClash(ScheduleModel candidate, Iterable<ScheduleModel> items) {
  final start = parseMinutes(candidate.startTime);
  final end = parseMinutes(candidate.endTime);
  if (start == null || end == null) return null;

  for (final other in items) {
    if (other.id == candidate.id || other.day != candidate.day) continue;
    final otherStart = parseMinutes(other.startTime);
    final otherEnd = parseMinutes(other.endTime);
    if (otherStart == null || otherEnd == null) continue;
    if (start < otherEnd && otherStart < end) return other;
  }
  return null;
}