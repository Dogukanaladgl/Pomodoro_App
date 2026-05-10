import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';

class CoursesNotifier extends Notifier<List<Course>> {
  @override
  List<Course> build() {
    final svc = ref.read(courseStorageProvider);
    final sub = svc.watch().listen((_) {
      state = svc.getAll();
    });
    ref.onDispose(sub.cancel);
    return svc.getAll();
  }
}

final coursesNotifierProvider =
    NotifierProvider<CoursesNotifier, List<Course>>(CoursesNotifier.new);

final selectedCourseProvider = StateProvider<Course?>((ref) => null);
