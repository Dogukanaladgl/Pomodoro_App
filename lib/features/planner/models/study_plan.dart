import 'package:hive/hive.dart';
import 'package:pomodoro_app/core/constants/hive_type_ids.dart';
import 'package:pomodoro_app/core/hive/hive_field_read.dart';

class StudyPlan {
  const StudyPlan({
    required this.id,
    required this.date,
    required this.courseId,
    required this.plannedMinutes,
    required this.completedMinutes,
  });

  final String id;
  final DateTime date;
  final String courseId;
  final int plannedMinutes;
  final int completedMinutes;

  StudyPlan copyWith({
    int? plannedMinutes,
    int? completedMinutes,
  }) {
    return StudyPlan(
      id: id,
      date: date,
      courseId: courseId,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      completedMinutes: completedMinutes ?? this.completedMinutes,
    );
  }
}

class StudyPlanAdapter extends TypeAdapter<StudyPlan> {
  @override
  final int typeId = HiveTypeIds.studyPlan;

  @override
  StudyPlan read(BinaryReader reader) {
    final fields = HiveFieldRead.readFieldMap(reader);
    return StudyPlan(
      id: HiveFieldRead.stringOr(fields, 0),
      date: HiveFieldRead.dateTimeOrNull(fields, 1) ?? DateTime.now(),
      courseId: HiveFieldRead.stringOr(fields, 2),
      plannedMinutes: HiveFieldRead.intOr(fields, 3),
      completedMinutes: HiveFieldRead.intOr(fields, 4),
    );
  }

  @override
  void write(BinaryWriter writer, StudyPlan obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.courseId)
      ..writeByte(3)
      ..write(obj.plannedMinutes)
      ..writeByte(4)
      ..write(obj.completedMinutes);
  }
}
