import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/core/utils/turkish_date_format.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/core/widgets/section_header.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/motivation/providers/focus_tree_provider.dart';
import 'package:pomodoro_app/features/planner/models/study_plan.dart';
import 'package:pomodoro_app/features/planner/services/plan_storage_service.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/statistics/services/statistics_service.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';
import 'package:fl_chart/fl_chart.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  DateTime _day = AppDateUtils.startOfDay(DateTime.now());

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Günlük'),
            Tab(text: 'Haftalık'),
            Tab(text: 'Aylık özet'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _DailyPlannerTab(day: _day, onPickDay: (d) => setState(() => _day = d)),
          _WeeklyPlannerTab(
            anchor: _day,
            onPickDay: (d) => setState(() => _day = d),
          ),
          _MonthlyOverviewTab(
            monthAnchor: _day,
            onPickMonth: (picked) => setState(() {
              _day = AppDateUtils.startOfDay(picked);
            }),
          ),
        ],
      ),
    );
  }
}

class _DailyPlannerTab extends ConsumerStatefulWidget {
  const _DailyPlannerTab({
    required this.day,
    required this.onPickDay,
  });

  final DateTime day;
  final ValueChanged<DateTime> onPickDay;

  @override
  ConsumerState<_DailyPlannerTab> createState() => _DailyPlannerTabState();
}

class _DailyPlannerTabState extends ConsumerState<_DailyPlannerTab> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void didUpdateWidget(covariant _DailyPlannerTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!AppDateUtils.isSameDay(oldWidget.day, widget.day)) {
      for (final c in _controllers.values) {
        c.dispose();
      }
      _controllers.clear();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String key, String initial) {
    return _controllers.putIfAbsent(
      key,
      () => TextEditingController(text: initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesNotifierProvider);
    final planSvc = ref.read(planStorageProvider);

    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingMd),
      children: [
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  TurkishDateFormats.fullDate(widget.day),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: widget.day,
                    firstDate: DateTime(DateTime.now().year - 1),
                    lastDate: DateTime(DateTime.now().year + 2),
                  );
                  if (picked != null) {
                    widget.onPickDay(AppDateUtils.startOfDay(picked));
                  }
                },
                child: const Text('Tarih'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const SectionHeader(title: 'Ders bazlı planlanan süre'),
        const SizedBox(height: 4),
        for (final c in courses)
          _PlanRow(
            key: ValueKey('${c.id}_${AppDateUtils.dayKey(widget.day)}'),
            course: c,
            day: widget.day,
            controllerFor: _controllerFor,
            planSvc: planSvc,
          ),
      ],
    );
  }
}

class _PlanRow extends ConsumerStatefulWidget {
  const _PlanRow({
    super.key,
    required this.course,
    required this.day,
    required this.controllerFor,
    required this.planSvc,
  });

  final Course course;
  final DateTime day;
  final TextEditingController Function(String id, String initial) controllerFor;
  final PlanStorageService planSvc;

  @override
  ConsumerState<_PlanRow> createState() => _PlanRowState();
}

class _PlanRowState extends ConsumerState<_PlanRow> {
  @override
  Widget build(BuildContext context) {
    ref.watch(sessionBoxWatchProvider);
    final sessionSvc = ref.read(sessionStorageProvider);
    final existing = widget.planSvc.findForDayAndCourse(
      widget.day,
      widget.course.id,
    );
    final planned = existing?.plannedMinutes ?? widget.course.dailyGoalMinutes;
    var completed = 0;
    for (final s in sessionSvc.sessionsForDay(widget.day)) {
      if (s.courseId == widget.course.id &&
          s.sessionType == SessionType.work &&
          s.completed) {
        completed += s.durationMinutes;
      }
    }

    final ctrlKey =
        '${widget.course.id}_${AppDateUtils.dayKey(widget.day)}';
    final ctrl = widget.controllerFor(ctrlKey, '$planned');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      widget.course.color.withValues(alpha: 0.15),
                  child:
                      Icon(widget.course.iconData, color: widget.course.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.course.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(
                      labelText: 'Planlanan (dk)',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final v = int.tryParse(ctrl.text) ?? planned;
                    final id = PlanStorageService.makeId(
                      widget.day,
                      widget.course.id,
                    );
                    final plan = StudyPlan(
                      id: id,
                      date: AppDateUtils.startOfDay(widget.day),
                      courseId: widget.course.id,
                      plannedMinutes: v,
                      completedMinutes: completed,
                    );
                    await widget.planSvc.upsert(plan);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Plan kaydedildi'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Gerçekleşen: ${DurationFormatUtils.humanReadableMinutes(completed)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyPlannerTab extends ConsumerWidget {
  const _WeeklyPlannerTab({
    required this.anchor,
    required this.onPickDay,
  });

  final DateTime anchor;
  final ValueChanged<DateTime> onPickDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionBoxWatchProvider);
    ref.watch(planBoxWatchProvider);
    final start = AppDateUtils.startOfWeekMonday(anchor);
    final days = AppDateUtils.daysInRange(start, start.add(const Duration(days: 6)))
        .toList();
    final planSvc = ref.read(planStorageProvider);
    final sessionSvc = ref.read(sessionStorageProvider);

    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingMd),
      children: [
        const SectionHeader(title: 'Haftalık görünüm'),
        Text(
          '${TurkishDateFormats.monthDay(start)} – ${TurkishDateFormats.monthDay(days.last)}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final d = days[i];
              final selected = AppDateUtils.isSameDay(d, anchor);
              final planned = planSvc.plannedMinutesForDay(d);
              final done = sessionSvc.completedWorkMinutesForDay(d);
              return               ChoiceChip(
                label: Text('${d.day} · $planned/$done'),
                selected: selected,
                onSelected: (_) => onPickDay(d),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seçili gün özeti',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Planlanan toplam: ${DurationFormatUtils.humanReadableMinutes(planSvc.plannedMinutesForDay(anchor))}',
              ),
              Text(
                'Gerçekleşen toplam: ${DurationFormatUtils.humanReadableMinutes(sessionSvc.completedWorkMinutesForDay(anchor))}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyOverviewTab extends ConsumerWidget {
  const _MonthlyOverviewTab({
    required this.monthAnchor,
    required this.onPickMonth,
  });

  final DateTime monthAnchor;
  final ValueChanged<DateTime> onPickMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = AppDateUtils.startOfMonth(monthAnchor);
    final end = AppDateUtils.endOfMonth(monthAnchor);
    final planSvc = ref.read(planStorageProvider);
    final stats = StatisticsService(ref.read(sessionStorageProvider));
    final courses = ref.watch(coursesNotifierProvider);

    final plans = planSvc.plansBetween(start, end);
    var plannedSum = 0;
    for (final p in plans) {
      plannedSum += p.plannedMinutes;
    }
    final actualSum = stats.totalWorkMinutesBetween(
      start,
      end.add(const Duration(days: 1)),
    );

    final byCourse = stats.minutesByCourseBetween(
      start,
      end.add(const Duration(days: 1)),
    );

    final spots = <PieChartSectionData>[];
    for (final c in courses) {
      final m = byCourse[c.id] ?? 0;
      if (m <= 0) continue;
      spots.add(
        PieChartSectionData(
          value: m.toDouble(),
          title: '${c.name}\n$m dk',
          color: c.color.withValues(alpha: 0.85),
          radius: 56,
          titleStyle: const TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingMd),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                TurkishDateFormats.monthYear(monthAnchor),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: monthAnchor,
                  firstDate: DateTime(DateTime.now().year - 2),
                  lastDate: DateTime(DateTime.now().year + 3),
                );
                if (picked != null && context.mounted) {
                  onPickMonth(picked);
                }
              },
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          ],
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Planlanan toplam',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(
                DurationFormatUtils.humanReadableMinutes(plannedSum),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Gerçekleşen toplam',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(
                DurationFormatUtils.humanReadableMinutes(actualSum),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (spots.isEmpty)
          AppCard(
            child: Text(
              'Bu ay için henüz çalışma kaydı yok.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          SizedBox(
            height: 240,
            child: PieChart(
              PieChartData(
                sections: spots,
                sectionsSpace: 2,
                centerSpaceRadius: 36,
              ),
            ),
          ),
      ],
    );
  }
}
