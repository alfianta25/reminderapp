import 'package:hive/hive.dart';
import '../models/reminder_model.dart';

class LocalDataSource {
  static const String _boxName = 'reminders';
  
  Future<Box<ReminderModel>> get _box async => await Hive.openBox<ReminderModel>(_boxName);

  Future<List<ReminderModel>> getAllReminders() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> addReminder(ReminderModel reminder) async {
    final box = await _box;
    await box.put(reminder.id, reminder);
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    final box = await _box;
    await box.put(reminder.id, reminder);
  }

  Future<void> deleteReminder(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Future<ReminderModel?> getReminderById(String id) async {
    final box = await _box;
    return box.get(id);
  }
}