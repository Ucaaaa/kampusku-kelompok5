import 'schedule_store.dart';

/// Menyamakan data SQLite dan Firestore dalam dua langkah:
/// 1. kirim perubahan lokal yang tertunda, 2. ambil data terbaru dari cloud.
class ScheduleSyncService {
  final ScheduleLocalStore local;
  final ScheduleRemoteStore remote;
  final Duration timeout;

  ScheduleSyncService({
    required this.local,
    required this.remote,
    this.timeout = const Duration(seconds: 10),
  });

  /// Melempar error jika cloud tidak bisa dihubungi. Perubahan yang belum
  /// terkirim tetap berada di antrean dan dicoba lagi pada sinkron berikutnya.
  Future<void> sync(String uid) async {
    final changes = await local.getPendingChanges(uid);
    if (changes.isNotEmpty) {
      final items = {
        for (final item in await local.getSchedules(uid)) item.id: item,
      };
      for (final change in changes) {
        final item = items[change.id];
        if (change.isDelete) {
          await remote.deleteSchedule(uid, change.id).timeout(timeout);
        } else if (item != null) {
          await remote.saveSchedule(item).timeout(timeout);
        }
        await local.completeChange(change);
      }
    }

    final cloudItems = await remote.fetchSchedules(uid).timeout(timeout);
    await local.replaceFromCloud(uid, cloudItems);
  }
}