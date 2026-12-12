import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/holiday_provider.dart';
import '../../utils/date_helpers.dart';

class HolidayScreen extends StatefulWidget {
  const HolidayScreen({super.key});

  @override
  State<HolidayScreen> createState() => _HolidayScreenState();
}

class _HolidayScreenState extends State<HolidayScreen> {
  late final Future<void> _initialLoad;

  String _formatHolidayDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : formatDate(date);
  }

  @override
  void initState() {
    super.initState();
    final provider = context.read<HolidayProvider>();
    _initialLoad = Future<void>.microtask(
      provider.load,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialLoad,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Consumer<HolidayProvider>(
          builder: (context, provider, _) {
            final years = [
              for (var year = DateTime.now().year - 1;
                  year <= DateTime.now().year + 2;
                  year++)
                year
            ];

            return Scaffold(
              body: provider.loading && provider.items.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => provider.load(forceRefresh: true),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          DropdownButtonFormField<int>(
                            initialValue: years.contains(provider.selectedYear)
                                ? provider.selectedYear
                                : years.first,
                            decoration:
                                const InputDecoration(labelText: 'Tahun'),
                            items: years
                                .map((year) => DropdownMenuItem(
                                    value: year, child: Text('$year')))
                                .toList(),
                            onChanged: provider.refreshing
                                ? null
                                : (year) {
                                    if (year != null) provider.load(year: year);
                                  },
                          ),
                          const SizedBox(height: 16),
                          if (provider.refreshing)
                            const LinearProgressIndicator(),
                          if (provider.error != null && provider.items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Column(
                                children: [
                                  const Icon(Icons.cloud_off,
                                      size: 48, color: Colors.grey),
                                  const SizedBox(height: 12),
                                  Text(provider.error!,
                                      textAlign: TextAlign.center),
                                  const SizedBox(height: 8),
                                  TextButton(
                                      onPressed: () =>
                                          provider.load(forceRefresh: true),
                                      child: const Text('Coba Lagi')),
                                ],
                              ),
                            )
                          else if (provider.items.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                  child: Text('Belum ada data hari libur.')),
                            )
                          else
                            ...provider.items.map(
                              (holiday) => Card(
                                child: ListTile(
                                  leading: const Icon(Icons.event,
                                      color: Color(0xFF245B4A)),
                                  title: Text(holiday.localName),
                                  subtitle: Text(holiday.name),
                                  trailing:
                                      Text(_formatHolidayDate(holiday.date)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}
