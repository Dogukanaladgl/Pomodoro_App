import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/core/utils/turkish_date_format.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/core/widgets/section_header.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/motivation/providers/focus_tree_provider.dart';
import 'package:pomodoro_app/features/statistics/providers/statistics_providers.dart';
import 'package:fl_chart/fl_chart.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionBoxWatchProvider);
    ref.watch(planBoxWatchProvider);
    final stats = ref.watch(statisticsServiceProvider);
    final courses = ref.watch(coursesNotifierProvider);
    final planSvc = ref.read(planStorageProvider);
    final today = AppDateUtils.startOfDay(DateTime.now());
    final weekStart = AppDateUtils.startOfWeekMonday(today);
    final weekEnd = AppDateUtils.endOfWeekSunday(today);
    final monthStart = AppDateUtils.startOfMonth(today);
    final monthEnd = AppDateUtils.endOfMonth(today);

    final dayTotal = stats.totalWorkMinutesBetween(
      today,
      today.add(const Duration(days: 1)),
    );
    final weekTotal = stats.totalWorkMinutesBetween(
      weekStart,
      weekEnd.add(const Duration(days: 1)),
    );
    final monthTotal = stats.totalWorkMinutesBetween(
      monthStart,
      monthEnd.add(const Duration(days: 1)),
    );
    final avgWeek =
        stats.averageDailyMinutesLast7Days(today);
    final pomos = stats.completedPomodorosBetween(
      monthStart,
      monthEnd.add(const Duration(days: 1)),
    );
    final top = stats.topCourseBetween(
      monthStart,
      monthEnd.add(const Duration(days: 1)),
      courses,
    );
    final matched =
        courses.where((c) => c.id == top?.courseId).toList();
    final topName =
        top == null ? '—' : (matched.isEmpty ? '—' : matched.first.name);

    final last7 = stats.lastSevenDaysMinutes(today);
    final last7Labels = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return TurkishDateFormats.shortWeekday(d);
    });

    final courseSlices =
        stats.minutesByCourseBetween(weekStart, weekEnd.add(const Duration(days: 1)));
    final pieSections = <PieChartSectionData>[];
    for (final c in courses) {
      final m = courseSlices[c.id] ?? 0;
      if (m <= 0) continue;
      pieSections.add(
        PieChartSectionData(
          value: m.toDouble(),
          title: '${c.name}\n$m dk',
          color: c.color.withValues(alpha: 0.9),
          radius: 52,
          titleStyle: const TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final plannedWeek = planSvc.plansBetween(weekStart, weekEnd).fold<int>(
          0,
          (a, p) => a + p.plannedMinutes,
        );
    final doneWeek = stats.totalWorkMinutesBetween(
      weekStart,
      weekEnd.add(const Duration(days: 1)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingMd),
        children: [
          _SummaryGrid(
            dayTotal: dayTotal,
            weekTotal: weekTotal,
            monthTotal: monthTotal,
            avgDaily: avgWeek,
            pomodoros: pomos,
            topCourse: topName,
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Son 7 gün (dk)'),
          SizedBox(
            height: 220,
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
              child: BarChart(
                BarChartData(
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          if (i < 0 || i >= last7Labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              last7Labels[i],
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, meta) => Text(
                          v.toInt().toString(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 30,
                  ),
                  barGroups: [
                    for (var i = 0; i < last7.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: last7[i].toDouble(),
                            width: 14,
                            borderRadius: BorderRadius.circular(6),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Haftalık ders dağılımı'),
          if (pieSections.isEmpty)
            AppCard(
              child: Text(
                'Bu hafta henüz çalışma yok.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            SizedBox(
              height: 240,
              child: PieChart(
                PieChartData(
                  sections: pieSections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Planlanan / gerçekleşen (bu hafta)'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Planlanan: ${DurationFormatUtils.humanReadableMinutes(plannedWeek)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Gerçekleşen: ${DurationFormatUtils.humanReadableMinutes(doneWeek)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: plannedWeek == 0
                      ? null
                      : (doneWeek / plannedWeek).clamp(0, 1).toDouble(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.dayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.avgDaily,
    required this.pomodoros,
    required this.topCourse,
  });

  final int dayTotal;
  final int weekTotal;
  final int monthTotal;
  final double avgDaily;
  final int pomodoros;
  final String topCourse;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Bugün',
        DurationFormatUtils.humanReadableMinutes(dayTotal),
      ),
      (
        'Bu hafta',
        DurationFormatUtils.humanReadableMinutes(weekTotal),
      ),
      (
        'Bu ay',
        DurationFormatUtils.humanReadableMinutes(monthTotal),
      ),
      (
        '7 gün ort. (günlük)',
        '${avgDaily.toStringAsFixed(0)} dk',
      ),
      (
        'Bu ay pomodoro',
        '$pomodoros',
      ),
      (
        'En çok çalışılan (ay)',
        topCourse,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 104,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final it = items[i];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                it.$1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Text(
                it.$2,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
