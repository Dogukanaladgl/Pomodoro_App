import 'package:hive/hive.dart';
import 'package:pomodoro_app/core/constants/hive_type_ids.dart';
import 'package:pomodoro_app/core/hive/hive_field_read.dart';

/// Günlük odak ağacı; gelecekte evcil hayvan modülü için genişlemeye uygun alanlar.
class FocusTreeState {
  const FocusTreeState({
    required this.dateKey,
    required this.progressPercent,
    required this.level,
    required this.totalWaterCount,
  });

  final String dateKey;
  final double progressPercent;
  final int level;
  final int totalWaterCount;

  FocusTreeState copyWith({
    double? progressPercent,
    int? level,
    int? totalWaterCount,
  }) {
    return FocusTreeState(
      dateKey: dateKey,
      progressPercent: progressPercent ?? this.progressPercent,
      level: level ?? this.level,
      totalWaterCount: totalWaterCount ?? this.totalWaterCount,
    );
  }
}

class FocusTreeStateAdapter extends TypeAdapter<FocusTreeState> {
  @override
  final int typeId = HiveTypeIds.focusTreeState;

  @override
  FocusTreeState read(BinaryReader reader) {
    final fields = HiveFieldRead.readFieldMap(reader);
    return FocusTreeState(
      dateKey: HiveFieldRead.stringOr(fields, 0),
      progressPercent: HiveFieldRead.doubleOr(fields, 1),
      level: HiveFieldRead.intOr(fields, 2),
      totalWaterCount: HiveFieldRead.intOr(fields, 3),
    );
  }

  @override
  void write(BinaryWriter writer, FocusTreeState obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.dateKey)
      ..writeByte(1)
      ..write(obj.progressPercent)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.totalWaterCount);
  }
}
