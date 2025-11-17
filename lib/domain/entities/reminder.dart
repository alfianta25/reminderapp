import 'package:equatable/equatable.dart';

class Reminder extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isActive;
  final ReminderType type;
  final double? latitude;
  final double? longitude;
  final String? locationName;

  const Reminder({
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

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dateTime,
        isActive,
        type,
        latitude,
        longitude,
        locationName,
      ];
}

enum ReminderType { time, location }