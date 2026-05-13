import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    tz.setLocalLocation(
      tz.getLocation('Asia/Jakarta'),
    );

    const android = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: android,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings,
    );

    final androidPlugin =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required DateTime dueDate,
  }) async {
    final now = DateTime.now();

    final dueOnlyDate = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    final nowOnlyDate = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final difference = dueOnlyDate.difference(nowOnlyDate).inDays;

    // Skip reminder jika due hari ini atau besok
    if (difference <= 1) {
      return;
    }

    // Reminder H-1 jam 19:00
    final reminderDate = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day - 1,
      19,
      0,
    );

    // Safety check
    if (reminderDate.isBefore(now)) {
      return;
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      'Reminder Tugas',
      'Besok deadline untuk "$title"',
      tz.TZDateTime.from(
        reminderDate,
        tz.local,
      ),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminder_channel',
          'Task Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),

      // Lebih aman untuk kebanyakan device Android
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,

      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> testSchedule() async {
    final scheduledTime = DateTime.now().add(
      const Duration(seconds: 30),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      1,
      'Test Schedule',
      'Notif test',
      tz.TZDateTime.from(
        scheduledTime,
        tz.local,
      ),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test Channel',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    print('Scheduled: $scheduledTime');
  }
}
