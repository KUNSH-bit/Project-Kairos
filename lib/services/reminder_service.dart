import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/timetable_slot.dart';

class ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _plugin.initialize(settings: settings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> syncClassReminders({
    required List<TimetableSlot> slots,
    required int leadMinutes,
  }) async {
    await init();

    // Clear previously scheduled reminders so rescheduled/cancelled slots don't linger
    await _plugin.cancelAll();

    final now = tz.TZDateTime.now(tz.local);

    const androidDetails = AndroidNotificationDetails(
      'class_reminders_channel',
      'Class Reminders',
      channelDescription: 'Upcoming class alerts before start time',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      if (slot.isCancelled) continue;

      final triggerLocal = tz.TZDateTime.from(
        slot.startTime.subtract(Duration(minutes: leadMinutes)),
        tz.local,
      );

      if (triggerLocal.isAfter(now)) {
        await _plugin.zonedSchedule(
          id: 1000 + i,
          title: '${slot.subjectName} in $leadMinutes min',
          body: 'Room ${slot.room} • ${slot.professorName}',
          scheduledDate: triggerLocal,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    }
  }
}
