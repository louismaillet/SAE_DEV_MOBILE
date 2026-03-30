import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:timezone/timezone.dart' as tz;
import '../model/bookmarked_itinerary.dart';
import '../repository/bookmark_repository.dart';
import '../repository/settingsRepository.dart';

/// Manages push notifications for flight departure alerts
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  late FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  NotificationService._internal() {
    _plugin = FlutterLocalNotificationsPlugin();
  }

  factory NotificationService() {
    return _instance;
  }

  Future<bool> initialize() async {
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);
      _isInitialized = true;
      return await areNotificationsAvailable();
    } catch (_) {
      _isInitialized = false;
      return false;
    }
  }

  Future<bool> areNotificationsAvailable() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }

    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImplementation != null) {
      return await androidImplementation.areNotificationsEnabled() ?? false;
    }

    final iosImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosImplementation != null) {
      final permissions = await iosImplementation.checkPermissions();
      return permissions?.isEnabled ?? false;
    }

    return false;
  }

  Future<bool> requestNotificationAccess() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }

    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImplementation != null) {
      final isEnabled = await androidImplementation.areNotificationsEnabled();
      if (isEnabled ?? false) return true;

      await androidImplementation.requestNotificationsPermission();
      return await androidImplementation.areNotificationsEnabled() ?? false;
    }

    final iosImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosImplementation != null) {
      return await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return false;
  }

  /// Checks all bookmarks and schedules notifications for upcoming flights
  Future<void> checkAndScheduleNotifications() async {
    if (!await areNotificationsAvailable()) return;

    final prefs = NotificationPreferences();
    final isEnabled = await prefs.isNotificationsEnabled();
    if (!isEnabled) return;

    final hoursBeforeFlight = await prefs.getHoursBeforeNotification();
    final bookmarks = await BookmarkRepository().getBookmarks();
    final now = DateTime.now();

    for (final bookmark in bookmarks) {
      for (final flight in bookmark.flights) {
        final notificationTime = flight.departureAt.subtract(
          Duration(hours: hoursBeforeFlight),
        );

        if (notificationTime.isAfter(now) &&
            notificationTime.isBefore(now.add(const Duration(days: 30)))) {
          await _scheduleFlightNotification(flight, notificationTime);
        }
      }
    }
  }

  Future<void> _scheduleFlightNotification(
    Flight flight,
    DateTime scheduledTime,
  ) async {
    if (scheduledTime.isBefore(DateTime.now())) return;

    final androidDetails = AndroidNotificationDetails(
      'flight_notifications',
      'Notifications de vol',
      channelDescription: 'Notifications pour les vols à venir',
      importance: Importance.max,
      priority: Priority.high,
    );

    final notificationDetails = NotificationDetails(android: androidDetails);
    final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

    try {
      await _plugin.zonedSchedule(
        flight.number.hashCode,
        'Alerte de départ de vol',
        'Le vol ${flight.number} à destination de ${flight.arrivalAirportId} décolle bientôt !',
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
      );
    } on UnsupportedError {
      // Notifications are not supported on this device/platform.
    }
  }

  /// Shows an immediate notification for testing
  Future<bool> showTestNotification() async {
    final hasAccess = await requestNotificationAccess();
    if (!hasAccess) return false;

    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Notifications de test',
      channelDescription: 'Canal de notification de test',
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    try {
      await _plugin.show(
        0,
        'Notification de test',
        'Les notifications push fonctionnent !',
        notificationDetails,
      );
      return true;
    } on UnsupportedError {
      return false;
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!await areNotificationsAvailable()) return;

    try {
      await _plugin.cancelAll();
    } on UnsupportedError {
      // Notifications are not supported on this device/platform.
    }
  }
}
