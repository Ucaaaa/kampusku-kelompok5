import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title, message; const EmptyStateWidget({super.key, required this.title, required this.message});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.inbox_outlined, size: 44, color: Colors.grey), const SizedBox(height: 12), Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 6), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey))])));
}
