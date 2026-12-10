import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/schedule_model.dart';
import '../../providers/schedule_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/schedule_card.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with WidgetsBindingObserver {
  static const _all = 'Semua';
  String _selectedDay = _all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coba kirim data tertunda saat aplikasi dibuka kembali.
    if (state == AppLifecycleState.resumed) {
      context.read<ScheduleProvider>().sync();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([ScheduleModel? old]) async {
    final provider = context.read<ScheduleProvider>();
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.scheduleForm,
      arguments: old,
    );
    if (result is! ScheduleModel) return;

    try {
      await provider.save(result);
      if (mounted) _showMessage('Jadwal disimpan.');
    } catch (_) {
      if (mounted) _showMessage('Jadwal gagal disimpan. Coba lagi.');
    }
  }

  Future<void> _delete(ScheduleModel item) async {
    final provider = context.read<ScheduleProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('${item.course} (${item.day}) akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await provider.remove(item);
      if (mounted) _showMessage('Jadwal dihapus.');
    } catch (_) {
      if (mounted) _showMessage('Jadwal gagal dihapus. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();
    final items = _selectedDay == _all
        ? provider.items
        : provider.items.where((e) => e.day == _selectedDay).toList();

    return Scaffold(
      body: Column(
        children: [
          if (provider.syncing) const LinearProgressIndicator(),
          if (provider.syncError != null)
            Material(
              color: AppColors.secondary.withValues(alpha: 0.35),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.cloud_off),
                title: Text(provider.syncError!),
                subtitle: provider.pendingCount > 0
                    ? Text('${provider.pendingCount} perubahan menunggu dikirim.')
                    : null,
                trailing: TextButton(
                  onPressed: provider.syncing ? null : provider.sync,
                  child: const Text('Coba lagi'),
                ),
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (final day in [_all, ...weekDays])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(day),
                      selected: _selectedDay == day,
                      onSelected: (_) => setState(() => _selectedDay = day),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: provider.loading && provider.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: provider.sync,
                    child: items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              EmptyStateWidget(
                                title: 'Belum Ada Jadwal',
                                message: 'Tambahkan jadwal kuliah untuk mulai mengatur kegiatanmu.',
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            // Ruang bawah agar kartu tidak tertutup tombol tambah.
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            itemCount: items.length,
                            itemBuilder: (context, i) => ScheduleCard(
                              item: items[i],
                              onTap: () => _openForm(items[i]),
                              onDelete: () => _delete(items[i]),
                            ),
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-jadwal',
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Jadwal'),
      ),
    );
  }
}