import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/motivation/providers/focus_tree_provider.dart';
import 'package:pomodoro_app/features/motivation/widgets/focus_tree_card.dart';
import 'package:pomodoro_app/features/timer/models/pomodoro_phase.dart';
import 'package:pomodoro_app/features/timer/providers/pomodoro_notifier.dart';
import 'package:pomodoro_app/features/timer/widgets/timer_ring.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _celebratedToday = false;

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(pomodoroNotifierProvider);
    final notifier = ref.read(pomodoroNotifierProvider.notifier);
    final courses = ref.watch(coursesNotifierProvider);
    final selected = ref.watch(selectedCourseProvider);
    final goal = ref.watch(dailyGoalSnapshotProvider);
    final accent =
        selected?.color ?? Theme.of(context).colorScheme.primary;

    ref.listen(focusTreeTodayProvider, (prev, next) {
      if (!mounted) return;
      if (next.progressPercent >= 100 && !_celebratedToday) {
        _celebratedToday = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Günlük hedef tamamlandı — harikasın!'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
      if (next.progressPercent < 100) {
        _celebratedToday = false;
      }
    });

    final total = timer.segmentTotalSeconds <= 0
        ? 1
        : timer.segmentTotalSeconds;
    final elapsed = total - timer.remainingSeconds;
    final progress = elapsed / total;

    final phaseLabel = switch (timer.phase) {
      PomodoroPhase.idle => 'Hazır',
      PomodoroPhase.work => 'Çalışma',
      PomodoroPhase.breakTime => 'Mola',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingMd),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ders',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                _CoursePicker(
                  courses: courses,
                  selected: selected,
                  onPick: (c) =>
                      ref.read(selectedCourseProvider.notifier).state = c,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Text(
                  phaseLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TimerRing(
                  progress: progress.isNaN ? 0 : progress,
                  label: DurationFormatUtils.mmSs(timer.remainingSeconds),
                  accentColor: accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (selected == null) {
                      _showNeedCourse(context);
                      return;
                    }
                    if (timer.phase == PomodoroPhase.idle) {
                      notifier.start();
                    } else if (timer.isRunning) {
                      notifier.pause();
                    } else {
                      notifier.resume();
                    }
                  },
                  child: Text(
                    timer.phase == PomodoroPhase.idle
                        ? 'Başlat'
                        : (timer.isRunning ? 'Duraklat' : 'Sürdür'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: timer.phase == PomodoroPhase.idle &&
                          !timer.isRunning
                      ? null
                      : notifier.stop,
                  child: const Text('Sıfırla'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Günlük hedef',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  minHeight: 10,
                  value: (goal.percent / 100).clamp(0, 1),
                ),
                const SizedBox(height: 8),
                Text(
                  '${DurationFormatUtils.humanReadableMinutes(goal.completedMinutes)} / ${DurationFormatUtils.humanReadableMinutes(goal.goalMinutes)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const FocusTreeCard(),
        ],
      ),
    );
  }

  void _showNeedCourse(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Başlamadan önce bir ders seçmelisin.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _CoursePicker extends StatelessWidget {
  const _CoursePicker({
    required this.courses,
    required this.selected,
    required this.onPick,
  });

  final List<Course> courses;
  final Course? selected;
  final ValueChanged<Course> onPick;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return Text(
        'Önce Dersler sekmesinden ders ekle.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
      );
    }

    return InkWell(
      onTap: () async {
        final picked = await showModalBottomSheet<Course>(
          context: context,
          showDragHandle: true,
          builder: (ctx) {
            return SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Ders seç',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  for (final c in courses)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: c.color.withValues(alpha: 0.2),
                        child: Icon(c.iconData, color: c.color),
                      ),
                      title: Text(c.name),
                      onTap: () => Navigator.pop(ctx, c),
                    ),
                ],
              ),
            );
          },
        );
        if (picked != null) {
          onPick(picked);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  (selected?.color ?? Colors.grey).withValues(alpha: 0.2),
              child: Icon(
                selected?.iconData ?? Icons.menu_book_outlined,
                color: selected?.color ?? Colors.grey,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selected?.name ?? 'Ders seçin',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}
