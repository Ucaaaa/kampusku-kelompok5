import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../models/schedule_model.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/academic_activity.dart';
import '../../widgets/summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final schedules = context.watch<ScheduleProvider>().items;
    final tasks = context.watch<AssignmentProvider>().items;
    final name = user?.displayName?.split(' ').first ?? 'Mahasiswa';
    final now = DateTime.now();
    final today = todaySchedules(schedules, now);
    final tomorrow = tomorrowSchedules(schedules, now);
    final assignments = tasks.where((item) => !item.isCompleted).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Halo, $name!',
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          '${now.day} ${months[now.month - 1]} ${now.year}',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            SummaryCard(
              label: 'Jadwal tersimpan',
              value: '${schedules.length}',
              icon: Icons.calendar_month,
            ),
            const SizedBox(width: 12),
            SummaryCard(
              label: 'Tugas aktif',
              value: '${assignments.length}',
              icon: Icons.assignment_outlined,
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Aktivitas akademik',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _ScheduleSection(
          title: 'Jadwal Hari Ini',
          schedules: today,
          now: now,
          emptyMessage: 'Tidak ada jadwal hari ini.',
          onSeeAll: onNavigate == null ? null : () => onNavigate!(1),
        ),
        const SizedBox(height: 12),
        _ScheduleSection(
          title: 'Jadwal Besok',
          schedules: tomorrow,
          now: now,
          emptyMessage: 'Tidak ada jadwal besok.',
          onSeeAll: onNavigate == null ? null : () => onNavigate!(1),
        ),
        const SizedBox(height: 12),
        _AssignmentSection(
          assignments: assignments.take(3).toList(growable: false),
          now: now,
          onSeeAll: onNavigate == null ? null : () => onNavigate!(2),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1EC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFF245B4A)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tips: periksa jadwal dan tenggat tugas setiap pagi agar kegiatan kuliah lebih terencana.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({
    required this.title,
    required this.schedules,
    required this.now,
    required this.emptyMessage,
    this.onSeeAll,
  });

  final String title;
  final List<ScheduleModel> schedules;
  final DateTime now;
  final String emptyMessage;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      onSeeAll: onSeeAll,
      child: schedules.isEmpty
          ? Text(emptyMessage, style: const TextStyle(color: Colors.black54))
          : Column(
              children: schedules
                  .map(
                    (item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month),
                      title: Text(item.course),
                      subtitle: Text(
                        '${item.startTime}–${item.endTime} • ${item.room}',
                      ),
                      trailing: scheduleStatus(item, now).isEmpty
                          ? null
                          : Text(
                              scheduleStatus(item, now),
                              style: const TextStyle(fontSize: 12),
                            ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _AssignmentSection extends StatelessWidget {
  const _AssignmentSection({
    required this.assignments,
    required this.now,
    this.onSeeAll,
  });

  final List<AssignmentModel> assignments;
  final DateTime now;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Deadline Tugas Terdekat',
      onSeeAll: onSeeAll,
      child: assignments.isEmpty
          ? const Text(
              'Belum ada tugas aktif.',
              style: TextStyle(color: Colors.black54),
            )
          : Column(
              children: assignments
                  .map(
                    (item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.assignment_outlined),
                      title: Text(item.title),
                      subtitle: Text(item.course),
                      trailing: Text(
                        deadlineLabel(item.deadline, now),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.onSeeAll,
  });

  final String title;
  final Widget child;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: const Text('Lihat semua'),
                ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
