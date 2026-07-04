import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/briefing/briefing_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/study/study_screen.dart';
import '../../features/expense/expense_screen.dart';
import '../../features/goals/goals_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/reminders/add_reminder_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../data/services/user_prefs.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (ctx, state) => SplashScreen(
          onDone: () {
            if (UserPrefs.hasCompletedOnboarding) {
              ctx.go('/dashboard');
            } else {
              ctx.go('/onboarding');
            }
          },
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/briefing',
        builder: (ctx, state) => const BriefingScreen(),
      ),
      ShellRoute(
        builder: (ctx, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/dashboard',  builder: (ctx, state) => const DashboardScreen()),
          GoRoute(path: '/study',      builder: (ctx, state) => const StudyScreen()),
          GoRoute(path: '/expense',    builder: (ctx, state) => const ExpenseScreen()),
          GoRoute(path: '/goals',      builder: (ctx, state) => const GoalsScreen()),
          GoRoute(path: '/analytics',  builder: (ctx, state) => const AnalyticsScreen()),
          GoRoute(path: '/chat',       builder: (ctx, state) => const ChatScreen()),
          GoRoute(
            path: '/reminders',
            builder: (ctx, state) => const RemindersScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (ctx, state) => const AddReminderScreen(),
              ),
            ],
          ),
          GoRoute(path: '/settings',   builder: (ctx, state) => const SettingsScreen()),
        ],
      ),
    ],
  );
});
