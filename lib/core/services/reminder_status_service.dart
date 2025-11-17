import 'dart:async';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../constants/app_constants.dart';
import 'notification_service.dart';

class ReminderStatusService {
  static Timer? _timer;
  static ReminderRepository? _repository;
  static Function(List<Reminder>)? _onRemindersUpdated;

  static void initialize(ReminderRepository repository, Function(List<Reminder>) onRemindersUpdated) {
    _repository = repository;
    _onRemindersUpdated = onRemindersUpdated;
  }

  static void startMonitoring() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkAndUpdatePastDueReminders();
    });
  }

  static void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _checkAndUpdatePastDueReminders() async {
    if (_repository == null || _onRemindersUpdated == null) return;

    try {
      final reminders = await _repository!.getAllReminders();
      bool hasUpdates = false;
      List<Reminder> updatedReminders = [];
      final now = DateTime.now();

      for (final reminder in reminders) {
        if (reminder.type == ReminderType.time && 
            reminder.isActive && 
            reminder.dateTime.isBefore(now)) {
          
          // Trigger notification
          final motivationalPhrase = AppConstants.motivationalPhrases[
            DateTime.now().millisecond % AppConstants.motivationalPhrases.length
          ];
          
          await NotificationService.showInstantNotification(
            id: reminder.id.hashCode,
            title: '⏰ ${reminder.title}',
            body: '${reminder.description.isNotEmpty ? reminder.description : motivationalPhrase}',
          );
          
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
          updatedReminders.add(updatedReminder);
          hasUpdates = true;
        } else {
          updatedReminders.add(reminder);
        }
      }

      if (hasUpdates) {
        _onRemindersUpdated!(updatedReminders);
      }
    } catch (e) {
      print('Error checking past due reminders: $e');
    }
  }
}