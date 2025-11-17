import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import 'notification_service.dart';
import '../constants/app_constants.dart';

class LocationMonitorService {
  static StreamSubscription<Position>? _positionStream;
  static ReminderRepository? _repository;

  static void initialize(ReminderRepository repository) {
    _repository = repository;
  }

  static Future<void> startMonitoring() async {
    if (_repository == null) return;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      _checkLocationReminders(position);
    });
  }

  static void stopMonitoring() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  static Future<void> _checkLocationReminders(Position currentPosition) async {
    if (_repository == null) return;

    try {
      final reminders = await _repository!.getAllReminders();
      final locationReminders = reminders
          .where((r) => r.type == ReminderType.location && 
                       r.isActive && 
                       r.latitude != null && 
                       r.longitude != null)
          .toList();

      for (final reminder in locationReminders) {
        final distance = Geolocator.distanceBetween(
          currentPosition.latitude,
          currentPosition.longitude,
          reminder.latitude!,
          reminder.longitude!,
        );

        if (distance <= AppConstants.locationRadius) {
          await _triggerLocationReminder(reminder);
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  static Future<void> _triggerLocationReminder(Reminder reminder) async {
    await NotificationService.scheduleNotification(
      id: reminder.id.hashCode,
      title: '📍 ${reminder.title}',
      body: reminder.description.isEmpty 
          ? 'You\'ve arrived at ${reminder.locationName ?? "your location"}!'
          : reminder.description,
      scheduledTime: DateTime.now(),
    );

    // Deactivate the reminder to prevent repeated notifications
    final updatedReminder = Reminder(
      id: reminder.id,
      title: reminder.title,
      description: reminder.description,
      dateTime: reminder.dateTime,
      isActive: false,
      type: reminder.type,
      latitude: reminder.latitude,
      longitude: reminder.longitude,
      locationName: reminder.locationName,
    );

    await _repository!.updateReminder(updatedReminder);
  }
}