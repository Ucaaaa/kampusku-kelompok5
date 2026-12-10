import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/services/schedule_store.dart';
import 'package:kampusku/services/schedule_sync_service.dart';
import 'package:kampusku/utils/schedule_helpers.dart';

ScheduleModel schedule(String id, {String day = 'Senin', String start = '08:00', String end = '10:00'}) =>
    ScheduleModel(id: id, userId: 'u1', course: id, lecturer: 'Dosen', day: day, startTime: start, endTime: end, room: 'R1');

/// Tiruan SQLite di memori.
class FakeLocal implements ScheduleLocalStore {
  final items = <String, ScheduleModel>{};
  final pending = <String, PendingChange>{};
  int _revision = 0;

  @override
  Future<List<ScheduleModel>> getSchedules(String uid) async => items.values.toList();
  @override
  Future<void> saveSchedule(ScheduleModel item) async {
    items[item.id] = item;
    pending[item.id] = PendingChange(revision: ++_revision, id: item.id, isDelete: false);
  }
  @override
  Future<void> deleteSchedule(String uid, String id) async {
    items.remove(id);
    pending[id] = PendingChange(revision: ++_revision, id: id, isDelete: true);
  }
  @override
  Future<List<PendingChange>> getPendingChanges(String uid) async => pending.values.toList();
  @override
  Future<void> completeChange(PendingChange change) async =>
      pending.removeWhere((_, value) => value.revision == change.revision);
  @override
  Future<void> replaceFromCloud(String uid, List<ScheduleModel> cloud) async {
    items.removeWhere((id, _) => !pending.containsKey(id));
    for (final item in cloud) {
      if (!pending.containsKey(item.id)) items[item.id] = item;
    }
  }
}

/// Tiruan Firestore yang bisa dibuat offline.
class FakeRemote implements ScheduleRemoteStore {
  final items = <String, ScheduleModel>{};
  bool offline = false;

  void _check() {
    if (offline) throw Exception('offline');
  }

  @override
  Future<void> saveSchedule(ScheduleModel item) async {
    _check();
    items[item.id] = item;
  }
  @override
  Future<void> deleteSchedule(String uid, String id) async {
    _check();
    items.remove(id);
  }
  @override
  Future<List<ScheduleModel>> fetchSchedules(String uid) async {
    _check();
    return items.values.toList();
  }
}

void main() {
  late FakeLocal local;
  late FakeRemote remote;
  late ScheduleSyncService service;

  setUp(() {
    local = FakeLocal();
    remote = FakeRemote();
    service = ScheduleSyncService(local: local, remote: remote);
  });

  test('jadwal yang dibuat saat offline terkirim setelah online', () async {
    remote.offline = true;
    await local.saveSchedule(schedule('a'));
    await expectLater(service.sync('u1'), throwsException);
    expect(local.pending.length, 1);

    remote.offline = false;
    await service.sync('u1');
    expect(remote.items.keys, ['a']);
    expect(local.pending, isEmpty);
  });

  test('hapus saat offline tidak membuat data muncul lagi', () async {
    await local.saveSchedule(schedule('a'));
    await service.sync('u1');
    remote.offline = true;
    await local.deleteSchedule('u1', 'a');
    await expectLater(service.sync('u1'), throwsException);

    remote.offline = false;
    await service.sync('u1');
    expect(remote.items, isEmpty);
    expect(local.items, isEmpty);
  });

  test('data cloud diambil ke perangkat baru', () async {
    remote.items['a'] = schedule('a');
    await service.sync('u1');
    expect(local.items.keys, ['a']);
  });

  test('urutan mengikuti hari, bukan abjad', () {
    final sorted = sortSchedules([schedule('jumat', day: 'Jumat'), schedule('senin')]);
    expect(sorted.map((e) => e.id), ['senin', 'jumat']);
  });

  test('deteksi bentrok jadwal', () {
    final old = [schedule('a')];
    expect(findClash(schedule('b', start: '09:00', end: '11:00'), old)?.id, 'a');
    expect(findClash(schedule('b', start: '10:00', end: '11:00'), old), isNull);
    expect(findClash(schedule('a'), old), isNull);
  });

  test('format jam divalidasi', () {
    expect(parseMinutes('08:30'), 510);
    expect(parseMinutes('8.30'), isNull);
    expect(parseMinutes('25:00'), isNull);
  });
}