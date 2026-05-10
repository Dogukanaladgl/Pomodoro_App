import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:pomodoro_app/app.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:pomodoro_app/features/motivation/models/focus_tree_state.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_storage_service.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';
import 'package:pomodoro_app/features/planner/services/plan_storage_service.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';
import 'package:pomodoro_app/features/settings/services/settings_storage_service.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';
import 'package:pomodoro_app/features/timer/services/session_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late CourseStorageService courseStorage;
  late SessionStorageService sessionStorage;
  late PlanStorageService planStorage;
  late SettingsStorageService settingsStorage;
  late FocusTreeStorageService focusTreeStorage;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('pomodoro_hive_');
    Hive.init(tmp.path);
    Hive
      ..registerAdapter(CourseAdapter())
      ..registerAdapter(StudySessionAdapter())
      ..registerAdapter(StudyPlanAdapter())
      ..registerAdapter(UserSettingsAdapter())
      ..registerAdapter(FocusTreeStateAdapter());

    await Future.wait([
      Hive.openBox<Course>(HiveBoxes.courses),
      Hive.openBox<StudySession>(HiveBoxes.studySessions),
      Hive.openBox<StudyPlan>(HiveBoxes.studyPlans),
      Hive.openBox<UserSettings>(HiveBoxes.userSettings),
      Hive.openBox<FocusTreeState>(HiveBoxes.focusTree),
    ]);

    courseStorage = await CourseStorageService.open();
    await courseStorage.seedDefaultsIfEmpty();
    sessionStorage = await SessionStorageService.open();
    planStorage = await PlanStorageService.open();
    settingsStorage = await SettingsStorageService.open();
    focusTreeStorage = await FocusTreeStorageService.open();
  });

  tearDownAll(() async {
    await Hive.close();
    if (tmp.existsSync()) {
      tmp.deleteSync(recursive: true);
    }
  });

  testWidgets('PomodoroApp ilk frame hatasız', (tester) async {
    await tester.pumpWidget(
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
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('İstatistik'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
  });
}
