import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_app/core/hive/hive_boxes.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:uuid/uuid.dart';

class CourseStorageService {
  CourseStorageService(this._box);

  final Box<Course> _box;
  static const _uuid = Uuid();

  static Future<CourseStorageService> open() async {
    final box = Hive.box<Course>(HiveBoxes.courses);
    return CourseStorageService(box);
  }

  List<Course> getAll() {
    return _box.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Stream<BoxEvent> watch() => _box.watch();

  Course? getById(String id) => _box.get(id);

  Future<void> save(Course course) async {
    await _box.put(course.id, course);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> seedDefaultsIfEmpty() async {
    if (_box.isNotEmpty) return;

    final now = DateTime.now();
    final defaults = [
      _seed(
        name: 'Matematik',
        color: Colors.deepOrange,
        icon: Icons.calculate_outlined,
        daily: 120,
        weekly: 600,
        now: now,
      ),
      _seed(
        name: 'Programlama',
        color: Colors.blue,
        icon: Icons.code,
        daily: 90,
        weekly: 450,
        now: now,
      ),
      _seed(
        name: 'Veri Yapıları',
        color: Colors.purple,
        icon: Icons.layers_outlined,
        daily: 60,
        weekly: 300,
        now: now,
      ),
      _seed(
        name: 'İngilizce',
        color: Colors.green,
        icon: Icons.language,
        daily: 45,
        weekly: 240,
        now: now,
      ),
    ];

    for (final c in defaults) {
      await _box.put(c.id, c);
    }
  }

  Course _seed({
    required String name,
    required Color color,
    required IconData icon,
    required int daily,
    required int weekly,
    required DateTime now,
  }) {
    return Course(
      id: _uuid.v4(),
      name: name,
      colorValue: color.toARGB32(),
      dailyGoalMinutes: daily,
      weeklyGoalMinutes: weekly,
      createdAt: AppDateUtils.startOfDay(now),
      iconCodePoint: icon.codePoint,
      dailyQuestionGoal: 0,
      weeklyQuestionGoal: 0,
    );
  }
}
