import 'package:flutter/material.dart';

import '../models/schedule_model.dart';

class ScheduleCard extends StatelessWidget {
  final ScheduleModel item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ScheduleCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.menu_book)),
        title: Text(item.course, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            '${item.day} • ${item.startTime}–${item.endTime}',
            '${item.lecturer} | ${item.room}',
            if (item.notes.isNotEmpty) item.notes,
          ].join('\n'),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        onTap: onTap,
        trailing: IconButton(
          tooltip: 'Hapus jadwal',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}