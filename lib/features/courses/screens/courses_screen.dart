import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:pomodoro_app/features/courses/widgets/course_editor_sheet.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';

String _courseGoalSubtitle(Course c) {
  final parts = <String>[];
  if (c.dailyGoalMinutes > 0) {
    parts.add(
      'Günlük '
      '${DurationFormatUtils.humanReadableMinutes(c.dailyGoalMinutes)}',
    );
  }
  final wm = c.displayWeeklyMinutes;
  if (wm > 0) {
    parts.add(
      'Haftalık ${DurationFormatUtils.humanReadableMinutes(wm)}',
    );
  }
  if (c.dailyQuestionGoal > 0) {
    parts.add('Günlük ${c.dailyQuestionGoal} soru');
  }
  final wq = c.displayWeeklyQuestions;
  if (wq > 0) {
    parts.add('Haftalık $wq soru');
  }
  return parts.join(' · ');
}

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesNotifierProvider);
    final svc = ref.read(courseStorageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dersler'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context, null),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppConstants.paddingMd),
        itemCount: courses.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final c = courses[index];
          return AppCard(
            onTap: () {
              ref.read(selectedCourseProvider.notifier).state = c;
            },
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: c.color.withValues(alpha: 0.2),
                  child: Icon(c.iconData, color: c.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _courseGoalSubtitle(c),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openEditor(context, c),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(context, ref, svc, c),
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, Course? course) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => CourseEditorSheet(
        key: ValueKey<String>(course?.id ?? '__new_course__'),
        course: course,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CourseStorageService svc,
    Course course,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Dersi sil'),
          content: Text('"${course.name}" silinsin mi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await svc.delete(course.id);
      final sel = ref.read(selectedCourseProvider);
      if (sel?.id == course.id) {
        ref.read(selectedCourseProvider.notifier).state = null;
      }
    }
  }
}
