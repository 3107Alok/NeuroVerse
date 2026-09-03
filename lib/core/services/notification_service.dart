import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    // Initialize local timezones for scheduling exact morning reminders
    try {
      tz.initializeTimeZones();
    } catch (e) {
      debugPrint('Timezone initialization note: $e');
    }

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/launcher_icon');
    
    // Request permissions for Android 13+ (POST_NOTIFICATIONS)
    try {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request note: $e');
    }

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );

    _isInitialized = true;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) await init();

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'neuroverse_channel_id',
      'NeuroVerse Alerts',
      channelDescription: 'Notifications for caregiver requests and smart alerts',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/launcher_icon',
    );
    
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    
    await _flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: platformChannelSpecifics,
      payload: payload,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// Schedules daily morning reminder (defaults to 9:00 AM every single morning)
  Future<void> scheduleDailyReminder({int hour = 9, int minute = 0}) async {
    if (!_isInitialized) await init();

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'daily_reminder_channel',
      'Daily Reminders',
      channelDescription: 'Daily morning brain training exercises reminder',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/launcher_icon',
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    // Cancel old reminder with ID 999 to prevent duplicate notifications
    try {
      await _flutterLocalNotificationsPlugin.cancel(id: 999);
    } catch (_) {}

    final scheduledDate = _nextInstanceOfTime(hour, minute);

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: 999, // Fixed ID for daily reminder
        title: 'Daily Brain Training 🧠',
        body: 'Good morning! Ready for your quick cognitive exercises today? Let\'s keep your mind sharp!',
        scheduledDate: scheduledDate,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // Exact daily repetition at this hour/minute
      );
      debugPrint('Daily reminder scheduled successfully for $hour:${minute.toString().padLeft(2, '0')} every morning.');
    } catch (e) {
      debugPrint('Error scheduling zoned daily reminder: $e');
      // Fallback to periodicallyShow if zonedSchedule fails on older devices
      await _flutterLocalNotificationsPlugin.periodicallyShow(
        id: 999,
        title: 'Daily Brain Training 🧠',
        body: 'Good morning! Ready for your quick cognitive exercises today? Let\'s keep your mind sharp!',
        repeatInterval: RepeatInterval.daily,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Schedules evening catch-up reminder (defaults to 7:00 PM / 19:00)
  /// Triggers if user hasn't completed exercises today.
  Future<void> scheduleEveningReminder({int hour = 19, int minute = 0}) async {
    if (!_isInitialized) await init();

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'daily_reminder_channel',
      'Daily Reminders',
      channelDescription: 'Daily evening workout reminder',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/launcher_icon',
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    try {
      await _flutterLocalNotificationsPlugin.cancel(id: 998);
    } catch (_) {}

    final scheduledDate = _nextInstanceOfTime(hour, minute);

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: 998, // Fixed ID for evening reminder
        title: 'Evening Brain Workout 🌙',
        body: 'A gentle reminder: You haven\'t completed today\'s brain exercises yet! Spend 3 minutes to keep your streak alive 🔥',
        scheduledDate: scheduledDate,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('Evening reminder scheduled successfully for $hour:${minute.toString().padLeft(2, '0')}.');
    } catch (e) {
      debugPrint('Error scheduling zoned evening reminder: $e');
    }
  }

  /// Cancels today's evening reminder once the patient plays/completes their workout!
  Future<void> cancelEveningReminder() async {
    try {
      await _flutterLocalNotificationsPlugin.cancel(id: 998);
      debugPrint('Evening reminder cancelled because patient completed workout today.');
    } catch (e) {
      debugPrint('Error cancelling evening reminder: $e');
    }
  }

  /// Schedules both morning (9:00 AM) and evening catch-up (7:00 PM) reminders
  Future<void> scheduleDailyReminders() async {
    await scheduleDailyReminder(hour: 9, minute: 0);
    await scheduleEveningReminder(hour: 19, minute: 0);
  }
}
