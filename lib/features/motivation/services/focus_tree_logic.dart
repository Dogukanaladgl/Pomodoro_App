import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';

abstract final class FocusTreeLogic {
  static int dailyGoalMinutes({
    required List<StudyPlan> todayPlans,
    required List<Course> courses,
  }) {
    final planned =
        todayPlans.fold<int>(0, (a, p) => a + p.plannedMinutes);
    if (planned > 0) return planned;
    final fromCourses =
        courses.fold<int>(0, (a, c) => a + c.dailyGoalMinutes);
    return fromCourses > 0 ? fromCourses : 1;
  }

  static double progressPercent(int completedMinutes, int goalMinutes) {
    if (goalMinutes <= 0) return 0;
    final p = (completedMinutes / goalMinutes) * 100;
    if (p.isNaN || p.isInfinite) return 0;
    return p.clamp(0, 100);
  }

  static int levelFromPercent(double percent) {
    if (percent >= AppConstants.focusMilestone100) {
      return AppConstants.focusTreeLevelFull;
    }
    if (percent >= AppConstants.focusMilestone75) {
      return AppConstants.focusTreeLevelLeaves;
    }
    if (percent >= AppConstants.focusMilestone50) {
      return AppConstants.focusTreeLevelGrow;
    }
    if (percent >= AppConstants.focusMilestone25) {
      return AppConstants.focusTreeLevelSprout;
    }
    return 0;
  }
}
