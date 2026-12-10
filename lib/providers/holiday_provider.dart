import 'package:flutter/foundation.dart';

import '../models/holiday_model.dart';
import '../services/holiday_api_service.dart';

class HolidayProvider extends ChangeNotifier {
  HolidayProvider({HolidayApiService? service})
      : _service = service ?? HolidayApiService();

  final HolidayApiService _service;
  final Map<int, List<HolidayModel>> _cache = {};
  List<HolidayModel> items = [];
  int selectedYear = DateTime.now().year;
  bool loading = false;
  bool refreshing = false;
  String? error;

  Future<void> load({int? year, bool forceRefresh = false}) async {
    final targetYear = year ?? selectedYear;
    selectedYear = targetYear;
    error = null;
    if (!forceRefresh && _cache.containsKey(targetYear)) {
      items = _cache[targetYear]!;
      notifyListeners();
      return;
    }

    if (items.isEmpty) {
      loading = true;
    } else {
      refreshing = true;
    }
    notifyListeners();
    try {
      final result = await _service.fetchHolidays(targetYear);
      result.sort((a, b) => a.date.compareTo(b.date));
      _cache[targetYear] = result;
      items = result;
    } on HolidayApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Informasi hari libur belum dapat dimuat.';
    } finally {
      loading = false;
      refreshing = false;
      notifyListeners();
    }
  }
}
