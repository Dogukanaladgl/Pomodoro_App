import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';

class PlanStorageService {
  PlanStorageService(this._box);

  final Box<StudyPlan> _box;

  static Future<PlanStorageService> open() async {
    final box = Hive.box<StudyPlan>(HiveBoxes.studyPlans);
    return PlanStorageService(box);
  }

  static String makeId(DateTime day, String courseId) =>
      '${AppDateUtils.dayKey(day)}_$courseId';

  StudyPlan? findForDayAndCourse(DateTime day, String courseId) {
    final d = AppDateUtils.startOfDay(day);
    for (final p in _box.values) {
      if (AppDateUtils.isSameDay(p.date, d) && p.courseId == courseId) {
        return p;
      }
    }
    return null;
  }

  Future<void> upsert(StudyPlan plan) async {
    await _box.put(plan.id, plan);
  }

  Future<void> addCompletedMinutes({
    required DateTime day,
    required String courseId,
    required int minutes,
    required int fallbackPlannedFromCourseDaily,
  }) async {
    final normalized = AppDateUtils.startOfDay(day);
    final existing = findForDayAndCourse(normalized, courseId);
    final plan = existing ??
        StudyPlan(
          id: makeId(normalized, courseId),
          date: normalized,
          courseId: courseId,
          plannedMinutes: fallbackPlannedFromCourseDaily,
          completedMinutes: 0,
        );
    final updated = plan.copyWith(
      completedMinutes: plan.completedMinutes + minutes,
    );
    await _box.put(updated.id, updated);
  }

  List<StudyPlan> plansForDay(DateTime day) {
    return _box.values
        .where((p) => AppDateUtils.isSameDay(p.date, day))
        .toList();
  }

  List<StudyPlan> plansBetween(DateTime start, DateTime end) {
    final a = AppDateUtils.startOfDay(start);
    final b = AppDateUtils.startOfDay(end);
    return _box.values.where((p) {
      final d = AppDateUtils.startOfDay(p.date);
      return !d.isBefore(a) && !d.isAfter(b);
    }).toList();
  }

  int plannedMinutesForDay(DateTime day) {
    return plansForDay(day).fold<int>(
      0,
      (sum, p) => sum + p.plannedMinutes,
    );
  }

  Stream<BoxEvent> watch() => _box.watch();
}
