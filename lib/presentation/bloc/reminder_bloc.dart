import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/usecases/get_reminders.dart';
import '../../domain/usecases/add_reminder.dart';
import '../../domain/usecases/delete_reminder.dart';
import '../../domain/usecases/update_reminder.dart';

part 'reminder_event.dart';
part 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final GetReminders getReminders;
  final AddReminder addReminder;
  final DeleteReminder deleteReminder;
  final UpdateReminder updateReminder;

  ReminderBloc({
    required this.getReminders,
    required this.addReminder,
    required this.deleteReminder,
    required this.updateReminder,
  }) : super(ReminderInitial()) {
    on<LoadReminders>(_onLoadReminders);
    on<AddReminderEvent>(_onAddReminder);
    on<DeleteReminderEvent>(_onDeleteReminder);
    on<UpdateReminderEvent>(_onUpdateReminder);
  }

  Future<void> _onLoadReminders(LoadReminders event, Emitter<ReminderState> emit) async {
    emit(ReminderLoading());
    try {
      final reminders = await getReminders();
      emit(ReminderLoaded(reminders));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onAddReminder(AddReminderEvent event, Emitter<ReminderState> emit) async {
    try {
      await addReminder(event.reminder);
      add(LoadReminders());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onDeleteReminder(DeleteReminderEvent event, Emitter<ReminderState> emit) async {
    try {
      await deleteReminder(event.id);
      add(LoadReminders());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onUpdateReminder(UpdateReminderEvent event, Emitter<ReminderState> emit) async {
    try {
      await updateReminder(event.reminder);
      add(LoadReminders());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }
}