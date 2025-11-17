import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../constants/app_constants.dart';
import 'permission_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    final initialized = await _notifications.initialize(settings);
    if (initialized == true) {
      await _createNotificationChannel();
      _isInitialized = true;
    }
    
    return await requestNotificationPermissions();
  }

  static Future<void> _createNotificationChannel() async {
    if (Platform.isAndroid) {
      final androidImplementation = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        const channel = AndroidNotificationChannel(
          AppConstants.notificationChannelId,
          AppConstants.notificationChannelName,
          description: AppConstants.notificationChannelDescription,
          importance: Importance.high,
          enableVibration: true,
          playSound: true,
          showBadge: true,
        );
        await androidImplementation.createNotificationChannel(channel);
      }
    }
  }

  static Future<bool> requestNotificationPermissions() async {
    final hasPermission = await PermissionService.requestNotificationPermission();
    await _requestExactAlarmPermission();
    return hasPermission;
  }

  static Future<void> _requestExactAlarmPermission() async {
    final androidImplementation = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final hasPermission = await androidImplementation.canScheduleExactNotifications();
      if (hasPermission != true) {
        await androidImplementation.requestExactAlarmsPermission();
      }
    }
  }

  static Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    try {
      // Validate scheduled time is in the future
      if (scheduledTime.isBefore(DateTime.now())) {
        print('Cannot schedule notification for past time: $scheduledTime');
        return false;
      }

      // Convert to TZDateTime using local timezone
      final tzDateTime = tz.TZDateTime(
        tz.local,
        scheduledTime.year,
        scheduledTime.month,
        scheduledTime.day,
        scheduledTime.hour,
        scheduledTime.minute,
        scheduledTime.second,
        scheduledTime.millisecond,
      );
      
      print('Local time: $scheduledTime');
      print('TZ DateTime: $tzDateTime');
      print('Scheduling notification for: $tzDateTime (ID: $id)');
      
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tzDateTime,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            channelDescription: AppConstants.notificationChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            autoCancel: false,
            ongoing: false,
            showWhen: true,
            when: scheduledTime.millisecondsSinceEpoch,
            usesChronometer: false,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            ticker: title,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      
      // Verify notification was scheduled
      final pendingNotifications = await _notifications.pendingNotificationRequests();
      final isScheduled = pendingNotifications.any((notification) => notification.id == id);
      print('Notification scheduled successfully: $isScheduled');
      
      return isScheduled;
    } catch (e) {
      print('Failed to schedule notification: $e');
      return false;
    }
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _notifications.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            channelDescription: AppConstants.notificationChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            autoCancel: false,
            ongoing: false,
            showWhen: true,
            when: DateTime.now().millisecondsSinceEpoch,
            usesChronometer: false,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            ticker: title,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      print('Instant notification shown: $title');
    } catch (e) {
      print('Failed to show instant notification: $e');
    }
  }
}