import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:math';

class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC')); // Simplified for dummy initialization

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap
      },
    );

    _initialized = true;
  }

  Future<int> scheduleMaintenanceReminder({
    required int? existingId,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required bool isRecurring,
  }) async {
    await initialize();
    
    final int notificationId = existingId ?? Random().nextInt(1000000);

    const androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'maintenance_channel',
      'Maintenance Reminders',
      channelDescription: 'Reminders for routine aquarium and pond maintenance',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    const platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    // Cancel old one just in case we are editing
    if (existingId != null) {
      await cancelReminder(existingId);
    }

    // Only schedule if it's in the future
    if (scheduledDate.isAfter(DateTime.now())) {
      final scheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);
      
      await _notificationsPlugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        notificationDetails: platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: isRecurring ? DateTimeComponents.time : null, // Simplistic recurring logic setup
      );
    }

    return notificationId;
  }

  Future<void> cancelReminder(int reminderId) async {
    await initialize();
    await _notificationsPlugin.cancel(id: reminderId);
  }
}
