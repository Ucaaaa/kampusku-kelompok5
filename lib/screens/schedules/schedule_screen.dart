
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/empty_state_widget.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../models/schedule_model.dart';
import '../../utils/constants.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  Future<void> _form({ScheduleModel? old}) async {
    final form = GlobalKey<FormState>();

    final course = TextEditingController(text: old?.course ?? '');
    final lecturer = TextEditingController(text: old?.lecturer ?? '');
    final room = TextEditingController(text: old?.room ?? '');
    final start = TextEditingController(text: old?.startTime ?? '08:00');
    final end = TextEditingController(text: old?.endTime ?? '09:00');
    final notes = TextEditingController(text: old?.notes ?? '');

    String day = old?.day ?? 'Senin';

    final uid = context.read<AuthProvider>().user!.uid;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: Text(
                old == null ? 'Tambah Jadwal' : 'Ubah Jadwal',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: course,
                        decoration: const InputDecoration(
                          labelText: 'Nama Mata Kuliah',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Wajib diisi';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: lecturer,
                        decoration: const InputDecoration(
                          labelText: 'Nama Dosen',
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: day,
                        decoration: const InputDecoration(
                          labelText: 'Hari',
                        ),
                        items: weekDays.map((d) {
                          return DropdownMenuItem(
                            value: d,
                            child: Text(d),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setDialog(() {
                            day = v ?? day;
                          });
                        },
                      ),
                      TextFormField(
                        controller: start,
                        decoration: const InputDecoration(
                          labelText: 'Jam Mulai (HH:mm)',
                        ),
                      ),
                      TextFormField(
                        controller: end,
                        decoration: const InputDecoration(
                          labelText: 'Jam Selesai (HH:mm)',
                        ),
                      ),
                      TextFormField(
                        controller: room,
                        decoration: const InputDecoration(
                          labelText: 'Ruang Kelas',
                        ),
                      ),
                      TextFormField(
                        controller: notes,
                        decoration: const InputDecoration(
                          labelText: 'Catatan',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!form.currentState!.validate()) return;

                    context.read<ScheduleProvider>().save(
                          old: old,
                          uid: uid,
                          course: course.text,
                          lecturer: lecturer.text,
                          day: day,
                          start: start.text,
                          end: end.text,
                          room: room.text,
                          notes: notes.text,
                        );

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    course.dispose();
    lecturer.dispose();
    room.dispose();
    start.dispose();
    end.dispose();
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ScheduleProvider>().items;

    return Scaffold(
      body: items.isEmpty
          ? const EmptyStateWidget(
              title: 'Belum Ada Jadwal',
              message:
                  'Tambahkan jadwal kuliah untuk mulai mengatur kegiatanmu.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.menu_book),
                    ),
                    title: Text(item.course),
                    subtitle: Text(
                      '${item.day} • ${item.startTime}–${item.endTime}\n'
                      '${item.lecturer} | ${item.room}',
                    ),
                    isThreeLine: true,
                    onTap: () => _form(old: item),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await context
                            .read<ScheduleProvider>()
                            .remove(
                              context.read<AuthProvider>().user!.uid,
                              item.id,
                            );
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Jadwal'),
      ),
    );
  }
}
