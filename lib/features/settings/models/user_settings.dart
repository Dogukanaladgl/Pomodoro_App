import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/constants/hive_type_ids.dart';
import 'package:pomodoro_app/core/hive/hive_field_read.dart';

enum AppThemePreference {
  system,
  light,
  dark,
}

class UserSettings {
  const UserSettings({
    required this.workDurationMinutes,
    required this.breakDurationMinutes,
    required this.alarmEnabled,
    required this.vibrationEnabled,
    required this.themePreference,
    required this.seedColorValue,
  });

  final int workDurationMinutes;
  final int breakDurationMinutes;
  final bool alarmEnabled;
  final bool vibrationEnabled;
  final AppThemePreference themePreference;
  final int seedColorValue;

  ThemeMode get themeMode => switch (themePreference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  UserSettings copyWith({
    int? workDurationMinutes,
    int? breakDurationMinutes,
    bool? alarmEnabled,
    bool? vibrationEnabled,
    AppThemePreference? themePreference,
    int? seedColorValue,
  }) {
    return UserSettings(
      workDurationMinutes:
          workDurationMinutes ?? this.workDurationMinutes,
      breakDurationMinutes:
          breakDurationMinutes ?? this.breakDurationMinutes,
      alarmEnabled: alarmEnabled ?? this.alarmEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      themePreference: themePreference ?? this.themePreference,
      seedColorValue: seedColorValue ?? this.seedColorValue,
    );
  }

  static UserSettings defaults() => UserSettings(
        workDurationMinutes: AppConstants.defaultWorkMinutes,
        breakDurationMinutes: AppConstants.defaultBreakMinutes,
        alarmEnabled: true,
        vibrationEnabled: true,
        themePreference: AppThemePreference.system,
        seedColorValue: Colors.teal.toARGB32(),
      );
}

class UserSettingsAdapter extends TypeAdapter<UserSettings> {
  @override
  final int typeId = HiveTypeIds.userSettings;

  @override
  UserSettings read(BinaryReader reader) {
    final fields = HiveFieldRead.readFieldMap(reader);
    return UserSettings(
      workDurationMinutes: HiveFieldRead.intOr(
        fields,
        0,
        fallback: AppConstants.defaultWorkMinutes,
      ),
      breakDurationMinutes: HiveFieldRead.intOr(
        fields,
        1,
        fallback: AppConstants.defaultBreakMinutes,
      ),
      alarmEnabled: HiveFieldRead.boolOr(fields, 2, fallback: true),
      vibrationEnabled: HiveFieldRead.boolOr(fields, 3, fallback: true),
      themePreference: HiveFieldRead.enumByIndexOr(
        AppThemePreference.values,
        HiveFieldRead.intOr(fields, 4),
        fallback: AppThemePreference.system,
      ),
      seedColorValue: HiveFieldRead.intOr(
        fields,
        5,
        fallback: Colors.teal.toARGB32(),
      ),
    );
  }

  @override
  void write(BinaryWriter writer, UserSettings obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.workDurationMinutes)
      ..writeByte(1)
      ..write(obj.breakDurationMinutes)
      ..writeByte(2)
      ..write(obj.alarmEnabled)
      ..writeByte(3)
      ..write(obj.vibrationEnabled)
      ..writeByte(4)
      ..write(obj.themePreference.index)
      ..writeByte(5)
      ..write(obj.seedColorValue);
  }
}
