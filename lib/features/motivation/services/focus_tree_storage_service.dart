import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/motivation/models/focus_tree_state.dart';

class FocusTreeStorageService {
  FocusTreeStorageService(this._box);

  final Box<FocusTreeState> _box;

  static Future<FocusTreeStorageService> open() async {
    final box = Hive.box<FocusTreeState>(HiveBoxes.focusTree);
    return FocusTreeStorageService(box);
  }

  FocusTreeState? getForDay(DateTime day) {
    final key = AppDateUtils.dayKey(day);
    return _box.get(key);
  }

  Future<void> save(FocusTreeState state) async {
    await _box.put(state.dateKey, state);
  }
}
