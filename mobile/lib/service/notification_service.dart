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

  NotificationService._internal() {
    _plugin = FlutterLocalNotificationsPlugin();
  }

  factory NotificationService() {
    return _instance;
  }

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
  }

  /// Checks all bookmarks and schedules notifications for upcoming flights
  Future<void> checkAndScheduleNotifications() async {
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
  }

  /// Shows an immediate notification for testing
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Notifications de test',
      channelDescription: 'Canal de notification de test',
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0,
      'Notification de test',
      'Les notifications push fonctionnent !',
      notificationDetails,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}
