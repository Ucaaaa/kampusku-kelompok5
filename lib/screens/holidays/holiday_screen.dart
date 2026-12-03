
import 'package:flutter/material.dart';

import '../../services/holiday_api_service.dart';
import '../../utils/date_helpers.dart';

class HolidayScreen extends StatefulWidget {
  const HolidayScreen({super.key});

  @override
  State<HolidayScreen> createState() => _HolidayScreenState();
}

class _HolidayScreenState extends State<HolidayScreen> {
  late Future _future;

  final _api = HolidayApiService();

  @override
  void initState() {
    super.initState();
    _future = _api.fetchHolidays(DateTime.now().year);
  }

  Future<void> _refreshHolidays() async {
    final newFuture = _api.fetchHolidays(DateTime.now().year);

    setState(() {
      _future = newFuture;
    });

    await newFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Informasi hari libur belum dapat dimuat.',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _future = _api.fetchHolidays(
                            DateTime.now().year,
                          );
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = snapshot.data;

          if (items == null || items.isEmpty) {
            return const Center(
              child: Text('Belum ada data hari libur.'),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshHolidays,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final h = items[i];
                final date = DateTime.tryParse(h.date);

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.event,
                      color: Color(0xFF245B4A),
                    ),
                    title: Text(h.localName),
                    subtitle: Text(h.name),
                    trailing: Text(
                      date == null
                          ? h.date
                          : formatDate(date),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
