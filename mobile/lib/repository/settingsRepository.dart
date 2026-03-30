import 'package:shared_preferences/shared_preferences.dart';

class SettingRepository {
  static const THEME_KEY = "darkMode";
  saveSettings(bool value) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setBool(THEME_KEY, value);
  }

  Future<bool> getSettings() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getBool(THEME_KEY) ?? false;
  }
}

/// Stores and retrieves notification preferences from device storage
class NotificationPreferences {
  static const _enabledKey = 'notifications_enabled';
  static const _hoursBeforeKey = 'notification_hours_before';

  Future<bool> isNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  Future<int> getHoursBeforeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_hoursBeforeKey) ?? 24;
  }

  Future<void> setHoursBeforeNotification(int hours) async {
    final prefs = await SharedPreferences.getInstance();
    final validHours = hours.clamp(1, 72);
    await prefs.setInt(_hoursBeforeKey, validHours);
  }
}
