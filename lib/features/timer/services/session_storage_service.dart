import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';
import 'package:uuid/uuid.dart';

class SessionStorageService {
  SessionStorageService(this._box);

  final Box<StudySession> _box;
  static const _uuid = Uuid();

  static Future<SessionStorageService> open() async {
    final box = Hive.box<StudySession>(HiveBoxes.studySessions);
    return SessionStorageService(box);
  }

  Future<void> add(StudySession session) async {
    await _box.put(session.id, session);
  }

  List<StudySession> getAll() => _box.values.toList();

  Stream<BoxEvent> watch() => _box.watch();

  List<StudySession> sessionsForDay(DateTime day) {
    final start = AppDateUtils.startOfDay(day);
    final end = start.add(const Duration(days: 1));
    return _box.values.where((s) {
      return !s.startedAt.isBefore(start) && s.startedAt.isBefore(end);
    }).toList();
  }

  List<StudySession> sessionsBetween(DateTime start, DateTime end) {
    final a = AppDateUtils.startOfDay(start);
    final b = AppDateUtils.startOfDay(end).add(const Duration(days: 1));
    return _box.values.where((s) {
      return !s.startedAt.isBefore(a) && s.startedAt.isBefore(b);
    }).toList();
  }

  int completedWorkMinutesForDay(DateTime day) {
    var sum = 0;
    for (final s in sessionsForDay(day)) {
      if (s.completed && s.sessionType == SessionType.work) {
        sum += s.durationMinutes;
      }
    }
    return sum;
  }

  int completedPomodorosForDay(DateTime day) {
    var count = 0;
    for (final s in sessionsForDay(day)) {
      if (s.completed && s.sessionType == SessionType.work) {
        count += 1;
      }
    }
    return count;
  }

  String newId() => _uuid.v4();
}
