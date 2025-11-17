import 'package:hive/hive.dart';
import '../../domain/entities/reminder.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 0)
class ReminderModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime dateTime;

  @HiveField(4)
  bool isActive;

  @HiveField(5)
  int type; // 0 for time, 1 for location

  @HiveField(6)
  double? latitude;

  @HiveField(7)
  double? longitude;

  @HiveField(8)
  String? locationName;

  ReminderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.isActive,
    required this.type,
    this.latitude,
    this.longitude,
    this.locationName,
  });

  factory ReminderModel.fromEntity(Reminder reminder) {
    return ReminderModel(
      id: reminder.id,
      title: reminder.title,
      description: reminder.description,
      dateTime: reminder.dateTime,
      isActive: reminder.isActive,
      type: reminder.type == ReminderType.time ? 0 : 1,
      latitude: reminder.latitude,
      longitude: reminder.longitude,
      locationName: reminder.locationName,
    );
  }

  Reminder toEntity() {
    return Reminder(
      id: id,
      title: title,
      description: description,
      dateTime: dateTime,
      isActive: isActive,
      type: type == 0 ? ReminderType.time : ReminderType.location,
      latitude: latitude,
      longitude: longitude,
      locationName: locationName,
    );
  }
}