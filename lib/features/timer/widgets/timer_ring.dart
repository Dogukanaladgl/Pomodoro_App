import 'package:flutter/material.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';

class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.progress,
    required this.label,
    required this.accentColor,
    this.size = 240,
  });

  /// 0.0 – 1.0 tamamlanan süre oranı.
  final double progress;
  final String label;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stroke = 14.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: stroke,
              backgroundColor:
                  theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.6,
              ),
              color: accentColor,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: AppConstants.paddingSm),
              Text(
                'Odak',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
