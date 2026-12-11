import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Priority атауы плагинмен қақтығыспау үшін тек Task импортталады
import '../models/task.dart' show Task;

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadlines',
      'Дедлайн ескертулері',
      channelDescription: 'Тапсырма дедлайны туралы хабарламалар',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
  }

  /// Дедлайннан 1 сағат бұрын және дедлайн кезінде ескерту қояды.
  static Future<void> scheduleForTask(Task t) async {
    final id = t.id;
    if (id == null) return;
    await cancelForTask(id);
    if (t.isDone) return;

    final now = DateTime.now();
    final before = t.deadline.subtract(const Duration(hours: 1));

    if (before.isAfter(now)) {
      await _schedule(
        id * 10 + 1,
        'Дедлайн жақындады',
        '${t.title} — 1 сағаттан кейін',
        before,
      );
    }
    if (t.deadline.isAfter(now)) {
      await _schedule(id * 10 + 2, 'Дедлайн келді', t.title, t.deadline);
    }
  }

  static Future<void> cancelForTask(int taskId) async {
    for (final id in [taskId * 10 + 1, taskId * 10 + 2]) {
      try {
        await _plugin.cancel(id);
      } catch (error) {
        debugPrint('Ескерту жойылмады: $error');
      }
    }
  }

  static Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime when,
  ) async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? false;
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        _details,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Ескерту қойылмады: $e');
    }
  }
}
