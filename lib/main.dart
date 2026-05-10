import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/app.dart';
import 'package:pomodoro_app/core/hive/hive_init.dart';
import 'package:pomodoro_app/core/notifications/notification_service.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_storage_service.dart';
import 'package:pomodoro_app/features/planner/services/plan_storage_service.dart';
import 'package:pomodoro_app/features/settings/services/settings_storage_service.dart';
import 'package:pomodoro_app/features/timer/services/session_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveInit.setup();

  final courseStorage = await CourseStorageService.open();
  await courseStorage.seedDefaultsIfEmpty();

  final sessionStorage = await SessionStorageService.open();
  final planStorage = await PlanStorageService.open();
  final settingsStorage = await SettingsStorageService.open();
  final focusTreeStorage = await FocusTreeStorageService.open();

  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissionIfNeeded();

  runApp(
    ProviderScope(
      overrides: [
        courseStorageProvider.overrideWithValue(courseStorage),
        sessionStorageProvider.overrideWithValue(sessionStorage),
        planStorageProvider.overrideWithValue(planStorage),
        settingsStorageProvider.overrideWithValue(settingsStorage),
        focusTreeStorageProvider.overrideWithValue(focusTreeStorage),
      ],
      child: const PomodoroApp(),
    ),
  );
}
