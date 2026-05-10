import 'package:hive/hive.dart';
import 'package:pomodoro_app/core/constants/hive_type_ids.dart';
import 'package:pomodoro_app/core/hive/hive_field_read.dart';

enum SessionType {
  work,
  studyBreak,
}

class StudySession {
  const StudySession({
    required this.id,
    required this.courseId,
    required this.title,
    required this.startedAt,
    required this.endedAt,
    required this.durationMinutes,
    required this.sessionType,
    required this.completed,
  });

  final String id;
  final String courseId;
  final String title;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationMinutes;
  final SessionType sessionType;
  final bool completed;
}

class StudySessionAdapter extends TypeAdapter<StudySession> {
  @override
  final int typeId = HiveTypeIds.studySession;

  @override
  StudySession read(BinaryReader reader) {
    final fields = HiveFieldRead.readFieldMap(reader);
    return StudySession(
      id: HiveFieldRead.stringOr(fields, 0),
      courseId: HiveFieldRead.stringOr(fields, 1),
      title: HiveFieldRead.stringOr(fields, 2),
      startedAt: HiveFieldRead.dateTimeOrNull(fields, 3) ?? DateTime.now(),
      endedAt: HiveFieldRead.dateTimeOrNull(fields, 4) ?? DateTime.now(),
      durationMinutes: HiveFieldRead.intOr(fields, 5),
      sessionType: HiveFieldRead.enumByIndexOr(
        SessionType.values,
        HiveFieldRead.intOr(fields, 6),
        fallback: SessionType.work,
      ),
      completed: HiveFieldRead.boolOr(fields, 7),
    );
  }

  @override
  void write(BinaryWriter writer, StudySession obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.courseId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.startedAt)
      ..writeByte(4)
      ..write(obj.endedAt)
      ..writeByte(5)
      ..write(obj.durationMinutes)
      ..writeByte(6)
      ..write(obj.sessionType.index)
      ..writeByte(7)
      ..write(obj.completed);
  }
}
