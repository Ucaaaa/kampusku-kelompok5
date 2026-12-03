
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../providers/auth_provider.dart';
import '../../providers/assignment_provider.dart';
import '../../utils/date_helpers.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  Future<void> _form({AssignmentModel? old}) async {
    final form = GlobalKey<FormState>();

    final title = TextEditingController(text: old?.title ?? '');
    final course = TextEditingController(text: old?.course ?? '');
    final desc = TextEditingController(text: old?.description ?? '');

    DateTime deadline =
        old?.deadline ?? DateTime.now().add(const Duration(days: 7));

    String status = old?.status ?? 'Belum Selesai';

    final uid = context.read<AuthProvider>().user!.uid;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setD) {
            return AlertDialog(
              title: Text(old == null ? 'Tambah Tugas' : 'Ubah Tugas'),
              content: SingleChildScrollView(
                child: Form(
                  key: form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: title,
                        decoration: const InputDecoration(
                          labelText: 'Judul Tugas',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Wajib diisi';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: course,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                        ),
                      ),
                      TextFormField(
                        controller: desc,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                        ),
                        maxLines: 3,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tenggat'),
                        subtitle: Text(formatDate(deadline)),
                        trailing: IconButton(
                          icon: const Icon(Icons.calendar_month),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: deadline,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              setD(() {
                                deadline = picked;
                              });
                            }
                          },
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                        ),
                        items: [
                          'Belum Selesai',
                          'Selesai',
                          'Terlambat',
                        ].map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(s),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setD(() {
                            status = v ?? status;
                          });
                        },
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

                    context.read<AssignmentProvider>().save(
                          old: old,
                          uid: uid,
                          title: title.text,
                          course: course.text,
                          description: desc.text,
                          deadline: deadline,
                          status: status,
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

    title.dispose();
    course.dispose();
    desc.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AssignmentProvider>().items;

    return Scaffold(
      body: items.isEmpty
          ? const EmptyStateWidget(
              title: 'Belum Ada Tugas',
              message:
                  'Tambahkan tugas kuliah agar tenggat pengumpulanmu terpantau.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];

                final late = item.status != 'Selesai' &&
                    item.deadline.isBefore(DateTime.now());

                return Card(
                  child: ListTile(
                    leading: Icon(
                      item.status == 'Selesai'
                          ? Icons.check_circle
                          : Icons.assignment_outlined,
                      color: item.status == 'Selesai'
                          ? Colors.green
                          : late
                              ? Colors.red
                              : const Color(0xFF245B4A),
                    ),
                    title: Text(item.title),
                    subtitle: Text(
                      '${item.course}\n'
                      'Tenggat: ${formatDate(item.deadline)} • '
                      '${late ? 'Terlambat' : item.status}',
                    ),
                    isThreeLine: true,
                    onTap: () => _form(old: item),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'hapus') {
                          await context
                              .read<AssignmentProvider>()
                              .remove(
                                context.read<AuthProvider>().user!.uid,
                                item.id,
                              );
                        } else {
                          await context.read<AssignmentProvider>().save(
                                old: item,
                                uid: item.userId,
                                title: item.title,
                                course: item.course,
                                description: item.description,
                                deadline: item.deadline,
                                status: 'Selesai',
                              );
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'selesai',
                          child: Text('Tandai Selesai'),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}
