import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/holiday_model.dart';

class HolidayApiService {
  Future<List<HolidayModel>> fetchHolidays(int year) async {
    final uri = Uri.parse('${AppConfig.holidayBaseUrl}/$year/ID');
    final response = await http.get(uri).timeout(AppConfig.requestTimeout);
    if (response.statusCode != 200) throw Exception('Server mengembalikan status ${response.statusCode}.');
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((e) => HolidayModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
