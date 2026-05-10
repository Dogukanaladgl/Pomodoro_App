import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/motivation/models/focus_tree_state.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_logic.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';

final sessionBoxWatchProvider = StreamProvider<int>((ref) async* {
  final svc = ref.read(sessionStorageProvider);
  var n = 0;
  yield n;
  await for (final _ in svc.watch()) {
    yield ++n;
  }
});

final planBoxWatchProvider = StreamProvider<int>((ref) async* {
  final svc = ref.read(planStorageProvider);
  var n = 0;
  yield n;
  await for (final _ in svc.watch()) {
    yield ++n;
  }
});

final focusTreeTodayProvider = Provider<FocusTreeState>((ref) {
  ref.watch(sessionBoxWatchProvider);
  ref.watch(planBoxWatchProvider);
  ref.watch(coursesNotifierProvider);

  final day = DateTime.now();
  final sessionSvc = ref.read(sessionStorageProvider);
  final planSvc = ref.read(planStorageProvider);
  final courseSvc = ref.read(courseStorageProvider);

  final completed = sessionSvc.completedWorkMinutesForDay(day);
  final plans = planSvc.plansForDay(day);
  final courses = courseSvc.getAll();

  final goal = FocusTreeLogic.dailyGoalMinutes(
    todayPlans: plans,
    courses: courses,
  );
  final percent = FocusTreeLogic.progressPercent(completed, goal);
  final level = FocusTreeLogic.levelFromPercent(percent);
  final water = sessionSvc.completedPomodorosForDay(day);

  return FocusTreeState(
    dateKey: AppDateUtils.dayKey(day),
    progressPercent: percent,
    level: level,
    totalWaterCount: water,
  );
});

final dailyGoalSnapshotProvider = Provider<DailyGoalSnapshot>((ref) {
  ref.watch(sessionBoxWatchProvider);
  ref.watch(planBoxWatchProvider);
  ref.watch(coursesNotifierProvider);

  final day = DateTime.now();
  final sessionSvc = ref.read(sessionStorageProvider);
  final planSvc = ref.read(planStorageProvider);
  final courseSvc = ref.read(courseStorageProvider);

  final completed = sessionSvc.completedWorkMinutesForDay(day);
  final plans = planSvc.plansForDay(day);
  final courses = courseSvc.getAll();
  final goal = FocusTreeLogic.dailyGoalMinutes(
    todayPlans: plans,
    courses: courses,
  );

  return DailyGoalSnapshot(
    completedMinutes: completed,
    goalMinutes: goal,
    plansForToday: plans,
    courses: courses,
  );
});

class DailyGoalSnapshot {
  const DailyGoalSnapshot({
    required this.completedMinutes,
    required this.goalMinutes,
    required this.plansForToday,
    required this.courses,
  });

  final int completedMinutes;
  final int goalMinutes;
  final List<StudyPlan> plansForToday;
  final List<Course> courses;

  double get percent =>
      FocusTreeLogic.progressPercent(completedMinutes, goalMinutes);
}
