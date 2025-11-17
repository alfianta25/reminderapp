import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/date_symbol_data_local.dart';

import 'core/utils/app_theme.dart';
import 'core/services/permission_service.dart';

import 'data/models/reminder_model.dart';
import 'data/datasources/local_datasource.dart';
import 'data/repositories/reminder_repository_impl.dart';
import 'domain/usecases/get_reminders.dart';
import 'domain/usecases/add_reminder.dart';
import 'domain/usecases/delete_reminder.dart';
import 'domain/usecases/update_reminder.dart';
import 'presentation/bloc/reminder_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'core/services/notification_service.dart';
import 'core/services/location_monitor_service.dart';
import 'core/services/reminder_status_service.dart';
import 'core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(ReminderModelAdapter());
  
  // Initialize timezone
  tz.initializeTimeZones();
  
  // Initialize Indonesian locale
  await initializeDateFormatting('id_ID', null);
  
  // Request permissions and initialize services
  try {
    await PermissionService.requestAllPermissions();
    final notificationPermissionGranted = await NotificationService.initialize();
    if (!notificationPermissionGranted) {
      print('Notification permission not granted');
    }
  } catch (e) {
    print('Permission initialization error: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final localDataSource = LocalDataSource();
        final repository = ReminderRepositoryImpl(localDataSource: localDataSource);
        
        final bloc = ReminderBloc(
          getReminders: GetReminders(repository),
          addReminder: AddReminder(repository),
          deleteReminder: DeleteReminder(repository),
          updateReminder: UpdateReminder(repository),
        );
        
        // Initialize location monitoring
        LocationMonitorService.initialize(repository);
        LocationMonitorService.startMonitoring();
        
        // Initialize reminder status monitoring
        ReminderStatusService.initialize(repository, (updatedReminders) {
          bloc.add(LoadReminders());
        });
        ReminderStatusService.startMonitoring();
        
        return bloc..add(LoadReminders());
      },
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('id', 'ID'),
        theme: AppTheme.lightTheme,
        home: const HomePage(),
      ),
    );
  }
}
