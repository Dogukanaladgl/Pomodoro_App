import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_storage_service.dart';
import 'package:pomodoro_app/features/planner/services/plan_storage_service.dart';
import 'package:pomodoro_app/features/settings/services/settings_storage_service.dart';
import 'package:pomodoro_app/features/timer/services/session_storage_service.dart';

final courseStorageProvider = Provider<CourseStorageService>(
  (ref) => throw UnimplementedError('courseStorageProvider'),
);

final sessionStorageProvider = Provider<SessionStorageService>(
  (ref) => throw UnimplementedError('sessionStorageProvider'),
);

final planStorageProvider = Provider<PlanStorageService>(
  (ref) => throw UnimplementedError('planStorageProvider'),
);

final settingsStorageProvider = Provider<SettingsStorageService>(
  (ref) => throw UnimplementedError('settingsStorageProvider'),
);

final focusTreeStorageProvider = Provider<FocusTreeStorageService>(
  (ref) => throw UnimplementedError('focusTreeStorageProvider'),
);
