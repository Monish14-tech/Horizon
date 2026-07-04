import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/reminder_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'horizon_main';
  static const _channelName = 'Horizon Notifications';

  static Future<void> init() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: 'Periodic updates and reminders from HORIZON',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  static const NotificationDetails _details =
      NotificationDetails(android: _androidDetails);

  // Show an immediate notification
  static Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }

  // Schedule periodic productivity check-ins every 3 hours
  static Future<void> schedulePeriodicReminders() async {
    final messages = [
      {'id': 100, 'title': '📚 Study Check-in', 'body': 'Have you made progress on your study plan today?'},
      {'id': 101, 'title': '🎯 Goals Update', 'body': 'Tick off a goal and keep the momentum going!'},
      {'id': 102, 'title': '💰 Finance Reminder', 'body': 'Don\'t forget to log today\'s expenses.'},
      {'id': 103, 'title': '⚡ Stay Focused!', 'body': 'You\'ve got this — keep pushing toward your goals.'},
    ];

    final now = DateTime.now();

    for (int i = 0; i < messages.length; i++) {
      var fire = DateTime(now.year, now.month, now.day, 9 + i * 3, 0);
      if (fire.isBefore(now)) {
        fire = fire.add(const Duration(days: 1));
      }

      final tzFire = tz.TZDateTime.from(fire, tz.local);
      try {
        await _plugin.zonedSchedule(
          id: messages[i]['id'] as int,
          title: messages[i]['title'] as String,
          body: messages[i]['body'] as String,
          scheduledDate: tzFire,
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {}
    }
  }

  static Future<void> scheduleReminder(Reminder reminder) async {
    if (!reminder.active) return;
    final id = reminder.id.hashCode;

    final now = DateTime.now();
    var fire = DateTime(now.year, now.month, now.day, reminder.hour, reminder.minute);
    if (!fire.isAfter(now)) fire = fire.add(const Duration(days: 1));

    if (reminder.repeat == RepeatType.weekdays) {
      while (fire.weekday == DateTime.saturday || fire.weekday == DateTime.sunday) {
        fire = fire.add(const Duration(days: 1));
      }
    }

    final tzFire = tz.TZDateTime.from(fire, tz.local);
    DateTimeComponents? matchComponents;
    switch (reminder.repeat) {
      case RepeatType.daily:
      case RepeatType.weekdays:
        matchComponents = DateTimeComponents.time;
        break;
      case RepeatType.weekly:
        matchComponents = DateTimeComponents.dayOfWeekAndTime;
        break;
      case RepeatType.once:
        matchComponents = null;
        break;
    }

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: '${reminder.emoji} ${reminder.title}',
        body: reminder.note.isNotEmpty ? reminder.note : 'Time to focus!',
        scheduledDate: tzFire,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: matchComponents,
      );
    } catch (_) {}
  }

  static Future<void> cancelReminder(Reminder reminder) async {
    try {
      await _plugin.cancel(id: reminder.id.hashCode);
    } catch (_) {}
  }
}
