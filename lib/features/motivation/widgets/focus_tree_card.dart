import 'package:flutter/material.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/features/motivation/providers/focus_tree_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FocusTreeCard extends ConsumerWidget {
  const FocusTreeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tree = ref.watch(focusTreeTodayProvider);
    final goal = ref.watch(dailyGoalSnapshotProvider);

    final stageLabel = _stageLabel(tree.level);
    final icon = _stageIcon(tree.level);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Hero(
                tag: 'focus-tree',
                child: AnimatedScale(
                  scale: 1 + (tree.level * 0.03),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    icon,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Focus Tree',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      stageLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius:
                BorderRadius.circular(AppConstants.cardRadius / 2),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: goal.percent / 100,
              backgroundColor:
                  theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bugün: ${DurationFormatUtils.humanReadableMinutes(goal.completedMinutes)} / ${DurationFormatUtils.humanReadableMinutes(goal.goalMinutes)}',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                '%${goal.percent.toStringAsFixed(0)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Su: ${tree.totalWaterCount} pomodoro',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _stageLabel(int level) {
    return switch (level) {
      0 => 'Tohum toprağı bekliyor',
      1 => 'Filizlendi',
      2 => 'Büyüdü',
      3 => 'Yapraklandı',
      _ => 'Tam gelişmiş ağaç',
    };
  }

  IconData _stageIcon(int level) {
    return switch (level) {
      0 => Icons.park_outlined,
      1 => Icons.eco_outlined,
      2 => Icons.forest_outlined,
      3 => Icons.park,
      _ => Icons.nature_people,
    };
  }
}
