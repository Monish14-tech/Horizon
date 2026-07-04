import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/models/reminder_model.dart';
import 'data/models/finance_model.dart';
import 'data/models/goal_model.dart';
import 'data/models/study_task_model.dart';
import 'data/services/gemini_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/user_prefs.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UserPrefs.init();
  GeminiService.init();
  await NotificationService.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF080b14),
  ));

  await Hive.initFlutter();
  Hive.registerAdapter(ReminderAdapter());
  Hive.registerAdapter(RepeatTypeAdapter());
  Hive.registerAdapter(FinanceModelAdapter());
  Hive.registerAdapter(GoalModelAdapter());
  Hive.registerAdapter(StudyTaskAdapter());

  await Hive.openBox<Reminder>('reminders');
  await Hive.openBox('settings');
  await Hive.openBox<GoalModel>('goals_v2');
  await Hive.openBox('study');
  await Hive.openBox<FinanceModel>('finances_v2');
  await Hive.openBox<StudyTask>('study_tasks');

  // Schedule periodic productivity notifications
  await NotificationService.schedulePeriodicReminders();

  runApp(const ProviderScope(child: HorizonApp()));
}

class HorizonApp extends ConsumerWidget {
  const HorizonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'HORIZON',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
