import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool reminders = true;
  Future<void> load() async { final prefs = await SharedPreferences.getInstance(); reminders = prefs.getBool('reminders') ?? true; notifyListeners(); }
  Future<void> setReminders(bool value) async { reminders = value; final prefs = await SharedPreferences.getInstance(); await prefs.setBool('reminders', value); notifyListeners(); }
}
