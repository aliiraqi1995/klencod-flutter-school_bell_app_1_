import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/day_schedule.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  static Future<void> playBellNow() async {
    if (!_ready) return;
    await _plugin.show(
      999999, 'جرس المدرسة', 'تجربة الجرس',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bell_channel', 'جرس المدرسة',
          importance: Importance.max, priority: Priority.high,
          playSound: true, sound: RawResourceAndroidNotificationSound('bell'),
        ),
        iOS: DarwinNotificationDetails(
          sound: 'bell.aiff', presentSound: true,
        ),
      ),
    );
  }

  // جدولة جرس كل الأيام المفعّلة لأسبوعين قادمين
  static Future<void> scheduleWeek(Map<int, DaySchedule> schedules) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    int id = 0;
    final now = tz.TZDateTime.now(tz.local);
    for (int offset = 0; offset < 14; offset++) {
      final date = now.add(Duration(days: offset));
      final s = schedules[date.weekday];
      if (s == null || !s.enabled) continue;
      for (final p in s.periods) {
        final when = tz.TZDateTime(
          tz.local, date.year, date.month, date.day,
          p.startMinutes ~/ 60, p.startMinutes % 60,
        );
        if (when.isBefore(now)) continue;
        await _plugin.zonedSchedule(
          id++, p.title, Period.fmt(p.startMinutes),
          when,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'bell_channel', 'جرس المدرسة',
              importance: Importance.max, priority: Priority.high,
              playSound: true,
              sound: RawResourceAndroidNotificationSound('bell'),
            ),
            iOS: DarwinNotificationDetails(
                sound: 'bell.aiff', presentSound: true),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  static Future<void> cancelAll() => _plugin.cancelAll();
}