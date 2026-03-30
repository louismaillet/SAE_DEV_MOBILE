import 'package:flutter/material.dart';
import '../repository/settingsRepository.dart';
import '../repository/notification_preferences.dart';
import '../service/notification_service.dart';

class SettingViewModel extends ChangeNotifier {
  late bool _isDark;
  late NotificationPreferences _notificationPreferences;
  late bool _notificationsEnabled;
  late int _hoursBeforeNotification;

  bool get isDark => _isDark;
  bool get notificationsEnabled => _notificationsEnabled;
  int get hoursBeforeNotification => _hoursBeforeNotification;

  SettingViewModel() {
    _isDark = false;
    _notificationsEnabled = true;
    _hoursBeforeNotification = 24;
    _notificationPreferences = NotificationPreferences();
    getSettings();
  }

  set isDark(bool value) {
    _isDark = value;
    SettingRepository().saveSettings(value);
    notifyListeners();
  }

  set notificationsEnabled(bool value) {
    _notificationsEnabled = value;
    _notificationPreferences.setNotificationsEnabled(value);
    if (value) {
      NotificationService().checkAndScheduleNotifications();
    } else {
      NotificationService().cancelAllNotifications();
    }
    notifyListeners();
  }

  set hoursBeforeNotification(int hours) {
    _hoursBeforeNotification = hours;
    _notificationPreferences.setHoursBeforeNotification(hours);
    NotificationService().checkAndScheduleNotifications();
    notifyListeners();
  }

  Future<void> getSettings() async {
    _isDark = await SettingRepository().getSettings();
    _notificationsEnabled =
        await _notificationPreferences.isNotificationsEnabled();
    _hoursBeforeNotification =
        await _notificationPreferences.getHoursBeforeNotification();
    notifyListeners();
  }
}