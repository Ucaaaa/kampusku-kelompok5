import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/holiday_model.dart';

class HolidayApiService {
  Future<List<HolidayModel>> fetchHolidays(int year) async {
    final uri = Uri.parse('${AppConfig.holidayBaseUrl}/$year/ID');
    try {
      final response = await http.get(uri).timeout(AppConfig.requestTimeout);
      if (response.statusCode != 200) {
        throw const HolidayApiException(
            'Server tidak dapat memproses permintaan.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const HolidayApiException('Format data server tidak valid.');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(HolidayModel.fromJson)
          .toList();
    } on HolidayApiException {
      rethrow;
    } on http.ClientException {
      throw const HolidayApiException('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw const HolidayApiException('Format data server tidak valid.');
    } on Exception catch (_) {
      throw const HolidayApiException('Permintaan hari libur gagal.');
    }
  }
}

class HolidayApiException implements Exception {
  const HolidayApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
