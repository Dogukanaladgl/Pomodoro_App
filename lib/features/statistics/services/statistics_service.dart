import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';
import 'package:pomodoro_app/features/timer/services/session_storage_service.dart';

class CourseSlice {
  const CourseSlice({
    required this.courseId,
    required this.minutes,
  });

  final String courseId;
  final int minutes;
}

class StatisticsService {
  StatisticsService(this._sessions);

  final SessionStorageService _sessions;

  int totalWorkMinutesBetween(DateTime start, DateTime end) {
    var sum = 0;
    for (final s in _sessions.sessionsBetween(start, end)) {
      if (s.completed && s.sessionType == SessionType.work) {
        sum += s.durationMinutes;
      }
    }
    return sum;
  }

  /// Son 7 günün günlük ortalama çalışma süresi (dakika).
  double averageDailyMinutesLast7Days(DateTime day) {
    final end =
        AppDateUtils.startOfDay(day).add(const Duration(days: 1));
    final start = AppDateUtils.startOfDay(day)
        .subtract(const Duration(days: 6));
    final total = totalWorkMinutesBetween(start, end);
    return total / 7;
  }

  Map<String, int> minutesByCourseBetween(
    DateTime start,
    DateTime end,
  ) {
    final map = <String, int>{};
    for (final s in _sessions.sessionsBetween(start, end)) {
      if (!s.completed || s.sessionType != SessionType.work) continue;
      map[s.courseId] = (map[s.courseId] ?? 0) + s.durationMinutes;
    }
    return map;
  }

  CourseSlice? topCourseBetween(
    DateTime start,
    DateTime end,
    List<Course> courses,
  ) {
    final map = minutesByCourseBetween(start, end);
    if (map.isEmpty) return null;
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.first;
    return CourseSlice(courseId: top.key, minutes: top.value);
  }

  int completedPomodorosBetween(DateTime start, DateTime end) {
    var c = 0;
    for (final s in _sessions.sessionsBetween(start, end)) {
      if (s.completed && s.sessionType == SessionType.work) {
        c += 1;
      }
    }
    return c;
  }

  List<int> lastSevenDaysMinutes(DateTime anchorDay) {
    final start =
        AppDateUtils.startOfDay(anchorDay).subtract(const Duration(days: 6));
    final out = <int>[];
    for (var i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      var sum = 0;
      for (final s in _sessions.sessionsForDay(d)) {
        if (s.completed && s.sessionType == SessionType.work) {
          sum += s.durationMinutes;
        }
      }
      out.add(sum);
    }
    return out;
  }

  List<int> lastFourWeeksMinutes(DateTime anchorDay) {
    final endWeek = AppDateUtils.endOfWeekSunday(anchorDay);
    final out = <int>[];
    for (var w = 0; w < 4; w++) {
      final end = endWeek.subtract(Duration(days: w * 7));
      final start = AppDateUtils.startOfWeekMonday(end);
      out.add(totalWorkMinutesBetween(start, end));
    }
    return out.reversed.toList();
  }
}
