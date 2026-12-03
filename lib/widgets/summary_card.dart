import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String label, value; final IconData icon; const SummaryCard({super.key, required this.label, required this.value, required this.icon});
  @override Widget build(BuildContext context) => Expanded(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: const Color(0xFF245B4A)), const SizedBox(height: 12), Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12))])));
}
