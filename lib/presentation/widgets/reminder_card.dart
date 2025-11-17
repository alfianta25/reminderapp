import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/reminder.dart';
import '../bloc/reminder_bloc.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;

  const ReminderCard({super.key, required this.reminder});

  bool get isPastDue {
    if (reminder.type == ReminderType.time) {
      return reminder.dateTime.isBefore(DateTime.now()) && !reminder.isActive;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: isPastDue
                ? [Colors.red[50]!, Colors.red[100]!]
                : reminder.type == ReminderType.time
                    ? [Theme.of(context).colorScheme.primary.withValues(alpha: 0.1), Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)]
                    : [Colors.green[50]!, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isPastDue
                          ? Colors.red[200]
                          : reminder.type == ReminderType.time
                              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                              : Colors.green[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isPastDue
                          ? Icons.schedule_outlined
                          : reminder.type == ReminderType.time
                              ? Icons.access_time
                              : Icons.location_on,
                      color: isPastDue
                          ? Colors.red[700]
                          : reminder.type == ReminderType.time
                              ? Theme.of(context).colorScheme.primary
                              : Colors.green[700],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isPastDue ? Colors.red[800] : Colors.grey[800],
                            decoration: isPastDue ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (reminder.description.isNotEmpty)
                          Text(
                            reminder.description,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.read<ReminderBloc>().add(DeleteReminderEvent(reminder.id));
                    },
                    icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          reminder.type == ReminderType.time
                              ? Icons.schedule
                              : Icons.place,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          reminder.type == ReminderType.time
                              ? DateFormat('dd/MM/yyyy - HH:mm', 'id_ID').format(reminder.dateTime)
                              : reminder.locationName ?? 'Location',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isPastDue) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red[300]!, width: 1),
                      ),
                      child: Text(
                        'TERLEWAT',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.red[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}