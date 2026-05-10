import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/constants/hive_type_ids.dart';
import 'package:pomodoro_app/core/hive/hive_field_read.dart';

class Course {
  const Course({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.dailyGoalMinutes,
    required this.weeklyGoalMinutes,
    required this.createdAt,
    required this.iconCodePoint,
    required this.dailyQuestionGoal,
    required this.weeklyQuestionGoal,
  });

  final String id;
  final String name;
  final int colorValue;
  /// Kullanıcı günlük süre girmediyse 0 olabilir (yalnızca haftalık tanımlıysa).
  final int dailyGoalMinutes;
  /// Kullanıcı haftalık girmediyse 0 olabilir; günlükten otomatik üretilen değer kayda yazılır.
  final int weeklyGoalMinutes;
  final DateTime createdAt;

  /// `CourseIconSet` içinden seçilen ikonun codePoint değeri.
  final int iconCodePoint;
  /// Günlük soru hedefi; yoksa 0.
  final int dailyQuestionGoal;
  /// Haftalık soru hedefi; yoksa 0 (günlük sorudan türetilen kayda yazılabilir).
  final int weeklyQuestionGoal;

  Color get color => Color(colorValue);

  IconData get iconData =>
      IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  /// Liste / kartlarda gösterilecek haftalık süre (dk).
  int get displayWeeklyMinutes =>
      weeklyGoalMinutes > 0
          ? weeklyGoalMinutes
          : (dailyGoalMinutes > 0
              ? dailyGoalMinutes * AppConstants.studyWeekWorkdays
              : 0);

  /// Liste / kartlarda gösterilecek haftalık soru sayısı.
  int get displayWeeklyQuestions =>
      weeklyQuestionGoal > 0
          ? weeklyQuestionGoal
          : (dailyQuestionGoal > 0
              ? dailyQuestionGoal * AppConstants.studyWeekWorkdays
              : 0);

  Course copyWith({
    String? name,
    int? colorValue,
    int? dailyGoalMinutes,
    int? weeklyGoalMinutes,
    int? iconCodePoint,
    int? dailyQuestionGoal,
    int? weeklyQuestionGoal,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      weeklyGoalMinutes: weeklyGoalMinutes ?? this.weeklyGoalMinutes,
      createdAt: createdAt,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      dailyQuestionGoal: dailyQuestionGoal ?? this.dailyQuestionGoal,
      weeklyQuestionGoal: weeklyQuestionGoal ?? this.weeklyQuestionGoal,
    );
  }
}

class CourseAdapter extends TypeAdapter<Course> {
  @override
  final int typeId = HiveTypeIds.course;

  @override
  Course read(BinaryReader reader) {
    final fields = HiveFieldRead.readFieldMap(reader);
    final created = HiveFieldRead.dateTimeOrNull(fields, 5);
    return Course(
      id: HiveFieldRead.stringOr(fields, 0),
      name: HiveFieldRead.stringOr(fields, 1),
      colorValue: HiveFieldRead.intOr(fields, 2, fallback: Colors.teal.toARGB32()),
      dailyGoalMinutes: HiveFieldRead.intOr(fields, 3),
      weeklyGoalMinutes: HiveFieldRead.intOr(fields, 4),
      createdAt: created ?? DateTime.now(),
      iconCodePoint: HiveFieldRead.intOr(
        fields,
        6,
        fallback: Icons.book_outlined.codePoint,
      ),
      dailyQuestionGoal: HiveFieldRead.intOr(fields, 7),
      weeklyQuestionGoal: HiveFieldRead.intOr(fields, 8),
    );
  }

  @override
  void write(BinaryWriter writer, Course obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.colorValue)
      ..writeByte(3)
      ..write(obj.dailyGoalMinutes)
      ..writeByte(4)
      ..write(obj.weeklyGoalMinutes)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.iconCodePoint)
      ..writeByte(7)
      ..write(obj.dailyQuestionGoal)
      ..writeByte(8)
      ..write(obj.weeklyQuestionGoal);
  }
}
