import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class BoosterNotificationScheduler {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // ------------------------------------------------------------
  // INITIALIZE NOTIFICATION SYSTEM
  // ------------------------------------------------------------
  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: android,
    );

    await _notifications.initialize(settings);

    // Timezone initialization
    tz.initializeTimeZones();
  }

  // ------------------------------------------------------------
  // SCHEDULE BOOSTER NOTIFICATION
  // ------------------------------------------------------------
  static Future<void> scheduleBoosterNotification({
    required int id,
    required DateTime dueDate,
    required String title,
    required String body,
  }) async {
    final tzDate = tz.TZDateTime.from(dueDate, tz.local);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'booster_channel',
          'Booster Reminders',
          channelDescription: 'Notifications for booster due dates',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  // ------------------------------------------------------------
  // CANCEL A SINGLE BOOSTER NOTIFICATION
  // ------------------------------------------------------------
  static Future<void> cancelBoosterNotifications(int id) async {
    await _notifications.cancel(id);
  }

  // ------------------------------------------------------------
  // OPTIONAL: CANCEL ALL BOOSTER NOTIFICATIONS
  // ------------------------------------------------------------
  static Future<void> cancelAllBoosters() async {
    await _notifications.cancelAll();
  }
}

