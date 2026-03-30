import 'package:flutter/material.dart';
import '../repository/settingsRepository.dart';
import '../service/notification_service.dart';

class SettingViewModel extends ChangeNotifier {
  late bool _isDark;
  late NotificationPreferences _notificationPreferences;
  late bool _notificationsEnabled;
  late int _hoursBeforeNotification;
  bool _notificationsAvailable = false;

  bool get isDark => _isDark;
  bool get notificationsEnabled => _notificationsEnabled;
  int get hoursBeforeNotification => _hoursBeforeNotification;
  bool get notificationsAvailable => _notificationsAvailable;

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

  Future<bool> setNotificationsEnabled(bool value) async {
    if (value) {
      final hasAccess = await NotificationService().requestNotificationAccess();
      _notificationsAvailable = hasAccess;
      if (!hasAccess) {
        _notificationsEnabled = false;
        await _notificationPreferences.setNotificationsEnabled(false);
        notifyListeners();
        return false;
      }
    }

    _notificationsEnabled = value;
    await _notificationPreferences.setNotificationsEnabled(value);
    _notificationsAvailable = await NotificationService()
        .areNotificationsAvailable();

    if (value) {
      await NotificationService().checkAndScheduleNotifications();
    } else {
      await NotificationService().cancelAllNotifications();
    }

    notifyListeners();
    return true;
  }

  Future<void> setHoursBeforeNotification(int hours) async {
    _hoursBeforeNotification = hours;
    await _notificationPreferences.setHoursBeforeNotification(hours);
    await NotificationService().checkAndScheduleNotifications();
    notifyListeners();
  }

  Future<void> getSettings() async {
    _isDark = await SettingRepository().getSettings();
    _notificationsEnabled = await _notificationPreferences
        .isNotificationsEnabled();
    _hoursBeforeNotification = await _notificationPreferences
        .getHoursBeforeNotification();
    _notificationsAvailable = await NotificationService()
        .areNotificationsAvailable();
    if (!_notificationsAvailable) {
      _notificationsEnabled = false;
    }
    notifyListeners();
  }
}
