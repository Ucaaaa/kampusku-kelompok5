import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/schedule_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/constants.dart';
import '../../utils/schedule_helpers.dart';
import '../../utils/validators.dart';

/// Menerima [ScheduleModel] lewat arguments (null = tambah baru) dan
/// mengembalikan hasil isian lewat Navigator.pop.
class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({super.key});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _form = GlobalKey<FormState>();
  final _course = TextEditingController();
  final _lecturer = TextEditingController();
  final _room = TextEditingController();
  final _start = TextEditingController(text: '08:00');
  final _end = TextEditingController(text: '09:40');
  final _notes = TextEditingController();
  String _day = weekDays.first;
  ScheduleModel? _old;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final old = ModalRoute.of(context)!.settings.arguments as ScheduleModel?;
    if (old == null) return;
    _old = old;
    _course.text = old.course;
    _lecturer.text = old.lecturer;
    _room.text = old.room;
    _start.text = old.startTime;
    _end.text = old.endTime;
    _notes.text = old.notes;
    if (weekDays.contains(old.day)) _day = old.day;
  }

  @override
  void dispose() {
    for (final controller in [_course, _lecturer, _room, _start, _end, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final minutes = parseMinutes(controller.text) ?? 8 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    controller.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }

  String? _validateEnd(String? value) {
    final end = parseMinutes(value ?? '');
    if (end == null) return 'Pilih jam selesai.';
    final start = parseMinutes(_start.text);
    if (start != null && end <= start) {
      return 'Jam selesai harus setelah jam mulai.';
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    final item = ScheduleModel(
      id: _old?.id ?? const Uuid().v4(),
      userId: context.read<AuthProvider>().user!.uid,
      course: _course.text.trim(),
      lecturer: _lecturer.text.trim(),
      day: _day,
      startTime: _start.text,
      endTime: _end.text,
      room: _room.text.trim(),
      notes: _notes.text.trim(),
    );

    final clash = findClash(item, context.read<ScheduleProvider>().items);
    if (clash != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bentrok dengan ${clash.course} (${clash.startTime}–${clash.endTime}).',
          ),
        ),
      );
      return;
    }

    Navigator.pop(context, item);
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool required = true,
    int maxLength = 60,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: controller,
        maxLength: maxLength,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: label),
        validator: required ? (v) => Validators.required(v, label) : null,
      ),
    );
  }

  Widget _timeField(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator,
  ) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () => _pickTime(controller),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.access_time),
        errorMaxLines: 3,
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'Tambah Jadwal' : 'Ubah Jadwal')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _textField(_course, 'Nama Mata Kuliah'),
                _textField(_lecturer, 'Nama Dosen'),
                DropdownButtonFormField<String>(
                  initialValue: _day,
                  decoration: const InputDecoration(labelText: 'Hari'),
                  items: [
                    for (final day in weekDays)
                      DropdownMenuItem(value: day, child: Text(day)),
                  ],
                  onChanged: (v) => _day = v ?? _day,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _timeField(
                        _start,
                        'Jam Mulai',
                        (v) => parseMinutes(v ?? '') == null ? 'Pilih jam mulai.' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _timeField(_end, 'Jam Selesai', _validateEnd)),
                  ],
                ),
                const SizedBox(height: 16),
                _textField(_room, 'Ruang Kelas', maxLength: 30),
                _textField(_notes, 'Catatan (opsional)', required: false, maxLength: 200, maxLines: 3),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}