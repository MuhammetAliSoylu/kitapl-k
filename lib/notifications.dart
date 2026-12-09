import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Günlük "kitap saati" hatırlatması.
class ReadingAlarm extends ChangeNotifier {
  ReadingAlarm._();
  static final ReadingAlarm instance = ReadingAlarm._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool enabled = false;
  TimeOfDay time = const TimeOfDay(hour: 21, minute: 0);

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    enabled = prefs.getBool('alarm_on') ?? false;
    time = TimeOfDay(
      hour: prefs.getInt('alarm_h') ?? 21,
      minute: prefs.getInt('alarm_m') ?? 0,
    );
    if (enabled) await _schedule();
  }

  Future<bool> _askPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }
    return true;
  }

  Future<void> _schedule() async {
    await _plugin.cancel(id: 1);
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: 1,
      title: 'Kitap saati 📚',
      body: 'Bugün biraz kitap okumaya ne dersin?',
      scheduledDate: at,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'kitap_saati',
          'Kitap saati',
          channelDescription: 'Günlük okuma hatırlatması',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('alarm_on', enabled);
    await prefs.setInt('alarm_h', time.hour);
    await prefs.setInt('alarm_m', time.minute);
  }

  /// Açılamazsa (izin verilmedi) false döner.
  Future<bool> setEnabled(bool on) async {
    if (on) {
      final ok = await _askPermission();
      if (!ok) return false;
      enabled = true;
      await _schedule();
    } else {
      enabled = false;
      await _plugin.cancel(id: 1);
    }
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> setTime(TimeOfDay t) async {
    time = t;
    if (enabled) await _schedule();
    await _save();
    notifyListeners();
  }
}
