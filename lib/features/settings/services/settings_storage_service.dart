import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';

class SettingsStorageService {
  SettingsStorageService(this._box);

  final Box<UserSettings> _box;
  static const _key = 'current';

  static Future<SettingsStorageService> open() async {
    final box = Hive.box<UserSettings>(HiveBoxes.userSettings);
    return SettingsStorageService(box);
  }

  UserSettings get() {
    final s = _box.get(_key) ?? UserSettings.defaults();
    final lo = AppConstants.minPomodoroDurationMinutes;
    final hi = AppConstants.maxPomodoroDurationMinutes;
    final w = s.workDurationMinutes.clamp(lo, hi);
    final b = s.breakDurationMinutes.clamp(lo, hi);
    if (w == s.workDurationMinutes && b == s.breakDurationMinutes) return s;
    return s.copyWith(workDurationMinutes: w, breakDurationMinutes: b);
  }

  Future<void> save(UserSettings settings) async {
    await _box.put(_key, settings);
  }

  Stream<BoxEvent> watch() => _box.watch();
}
