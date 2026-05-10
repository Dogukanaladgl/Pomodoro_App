import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/motivation/models/focus_tree_state.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';

import 'hive_boxes.dart';

abstract final class HiveInit {
  static Future<void> setup() async {
    await Hive.initFlutter();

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
  }
}
