import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/theme/app_theme.dart';
import 'package:pomodoro_app/features/settings/providers/user_settings_notifier.dart';
import 'package:pomodoro_app/features/shell/main_shell_screen.dart';

class PomodoroApp extends ConsumerWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(userSettingsNotifierProvider);
    final seed = Color(s.seedColorValue);

    return MaterialApp(
      title: AppConstants.appTitle,
      theme: AppTheme.light(seed),
      darkTheme: AppTheme.dark(seed),
      themeMode: s.themeMode,
      home: const MainShellScreen(),
    );
  }
}
