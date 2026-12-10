import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/date_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state_widget.dart';

class AssignmentScreen extends StatelessWidget {
  const AssignmentScreen({super.key});

  Future<void> _openForm(BuildContext context,
      {AssignmentModel? assignment}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AssignmentFormSheet(assignment: assignment),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            assignment == null
                ? 'Tugas berhasil ditambahkan.'
                : 'Tugas berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, AssignmentModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${item.title}" akan dihapus.'),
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

    if (confirmed != true || !context.mounted) return;

    final success = await context.read<AssignmentProvider>().remove(
          context.read<AuthProvider>().user!.uid,
          item.id,
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              success ? 'Tugas berhasil dihapus.' : 'Tugas gagal dihapus.'),
        ),
      );
    }
  }

  Future<void> _showDetails(BuildContext context, AssignmentModel item) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => _AssignmentDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentProvider>();
    final active = provider.items.where((item) => !item.isCompleted).toList();
    final completed = provider.items.where((item) => item.isCompleted).toList();

    active.sort((a, b) => a.deadline.compareTo(b.deadline));
    completed.sort((a, b) => b.deadline.compareTo(a.deadline));

    return Scaffold(
      body: provider.loading && provider.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null && provider.items.isEmpty
              ? _ErrorState(
                  message: provider.error!,
                  onRetry: () => provider.load(
                    context.read<AuthProvider>().user!.uid,
                  ),
                )
              : provider.items.isEmpty
                  ? const EmptyStateWidget(
                      title: 'Belum Ada Tugas',
                      message:
                          'Tambahkan tugas kuliah agar tenggat pengumpulanmu terpantau.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      children: [
                        if (active.isNotEmpty) ...[
                          const _SectionTitle(title: 'Tugas Aktif'),
                          ...active.map(
                            (item) => _AssignmentCard(
                              item: item,
                              onDetails: () => _showDetails(context, item),
                              onToggle: () => provider.toggleCompleted(
                                uid: context.read<AuthProvider>().user!.uid,
                                item: item,
                              ),
                              onEdit: () =>
                                  _openForm(context, assignment: item),
                              onDelete: () => _delete(context, item),
                            ),
                          ),
                        ],
                        if (completed.isNotEmpty) ...[
                          const _SectionTitle(title: 'Tugas Selesai'),
                          ...completed.map(
                            (item) => _AssignmentCard(
                              item: item,
                              onDetails: () => _showDetails(context, item),
                              onToggle: () => provider.toggleCompleted(
                                uid: context.read<AuthProvider>().user!.uid,
                                item: item,
                              ),
                              onEdit: () =>
                                  _openForm(context, assignment: item),
                              onDelete: () => _delete(context, item),
                            ),
                          ),
                        ],
                      ],
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}

class _AssignmentFormSheet extends StatefulWidget {
  const _AssignmentFormSheet({this.assignment});

  final AssignmentModel? assignment;

  @override
  State<_AssignmentFormSheet> createState() => _AssignmentFormSheetState();
}

class _AssignmentFormSheetState extends State<_AssignmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;
  late final TextEditingController _descriptionController;
  late DateTime _deadline;
  bool _submitting = false;

  bool get _isEditing => widget.assignment != null;

  @override
  void initState() {
    super.initState();
    final assignment = widget.assignment;
    _titleController = TextEditingController(text: assignment?.title ?? '');
    _courseController = TextEditingController(text: assignment?.course ?? '');
    _descriptionController =
        TextEditingController(text: assignment?.description ?? '');
    _deadline =
        assignment?.deadline ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: _isEditing && isOverdue(_deadline)
          ? dateOnly(_deadline)
          : dateOnly(DateTime.now()),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _deadline = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final success = await context.read<AssignmentProvider>().save(
          old: widget.assignment,
          uid: context.read<AuthProvider>().user!.uid,
          title: _titleController.text,
          course: _courseController.text,
          description: _descriptionController.text,
          deadline: _deadline,
          status: widget.assignment?.status ?? AssignmentModel.incompleteStatus,
        );

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    } else {
      setState(() => _submitting = false);
      final error = context.read<AssignmentProvider>().error;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isEditing ? 'Ubah Tugas' : 'Tambah Tugas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Tugas'),
                validator: Validators.title,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _courseController,
                decoration: const InputDecoration(labelText: 'Mata Kuliah'),
                validator: (value) => Validators.required(value, 'Mata kuliah'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
                maxLength: 500,
                validator: Validators.description,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tenggat'),
                subtitle: Text(formatDate(_deadline)),
                trailing: IconButton(
                  onPressed: _submitting ? null : _pickDeadline,
                  icon: const Icon(Icons.calendar_month),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({
    required this.item,
    required this.onDetails,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final AssignmentModel item;
  final VoidCallback onDetails;
  final Future<bool> Function() onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final overdue = item.isOverdue;
    final statusColor = item.isCompleted
        ? Colors.green
        : overdue
            ? Colors.red
            : const Color(0xFF245B4A);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 8, right: 4),
        leading: IconButton(
          tooltip: item.isCompleted ? 'Tandai belum selesai' : 'Tandai selesai',
          onPressed: () async {
            await onToggle();
          },
          icon: Icon(
            item.isCompleted
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: statusColor,
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('${item.course}\nTenggat: ${formatDate(item.deadline)}'),
        isThreeLine: true,
        onTap: onDetails,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}

class _AssignmentDetailSheet extends StatelessWidget {
  const _AssignmentDetailSheet({required this.item});

  final AssignmentModel item;

  @override
  Widget build(BuildContext context) {
    final status = item.displayStatus;
    final statusColor = item.isCompleted
        ? Colors.green
        : item.isOverdue
            ? Colors.red
            : const Color(0xFF245B4A);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _DetailRow(label: 'Mata Kuliah', value: item.course),
          _DetailRow(label: 'Tenggat', value: formatDate(item.deadline)),
          _DetailRow(
            label: 'Status',
            value: status,
            valueColor: statusColor,
          ),
          const SizedBox(height: 12),
          Text('Deskripsi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            item.description.trim().isEmpty
                ? 'Tidak ada deskripsi.'
                : item.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: valueColor == null ? null : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}
