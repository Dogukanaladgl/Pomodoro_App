import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/widgets/app_card.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';
import 'package:pomodoro_app/features/settings/providers/user_settings_notifier.dart';

/// Dakika tekerleği satır yüksekliği; seçim vurgusu ile aynı olmalı.
const double _pickerItemExtent = 44;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(userSettingsNotifierProvider);
    final notifier = ref.read(userSettingsNotifierProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? Colors.black : Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Ayarlar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingMd),
        children: [
          AppCard(
            glass: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pomodoro Süreleri',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                _DurationMinutePickerTile(
                  label: 'Çalışma (Dk)',
                  minutes: s.workDurationMinutes,
                  onChanged: (v) => notifier.patch(
                    (x) => x.copyWith(workDurationMinutes: v),
                  ),
                ),
                const SizedBox(height: 4),
                _DurationMinutePickerTile(
                  label: 'Mola (Dk)',
                  minutes: s.breakDurationMinutes,
                  onChanged: (v) => notifier.patch(
                    (x) => x.copyWith(breakDurationMinutes: v),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      notifier.patch(
                        (x) => x.copyWith(
                          workDurationMinutes:
                              AppConstants.defaultWorkMinutes,
                          breakDurationMinutes:
                              AppConstants.defaultBreakMinutes,
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings_backup_restore_rounded),
                    label: const Text('Varsayılan Sürelere Dön'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: const StadiumBorder(),
                      backgroundColor:
                          Theme.of(context).colorScheme.primary,
                      foregroundColor:
                          Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            glass: true,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Bildirim / Alarm Sesi'),
                  subtitle: const Text('Süre bitince bildirim göster'),
                  value: s.alarmEnabled,
                  onChanged: (v) => notifier.patch(
                    (x) => x.copyWith(alarmEnabled: v),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Titreşim'),
                  subtitle: const Text('Süre bitince titreşim'),
                  value: s.vibrationEnabled,
                  onChanged: (v) => notifier.patch(
                    (x) => x.copyWith(vibrationEnabled: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            glass: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<AppThemePreference>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemePreference.system,
                      label: Text('Sistem'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment(
                      value: AppThemePreference.light,
                      label: Text('Açık'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: AppThemePreference.dark,
                      label: Text('Koyu'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {s.themePreference},
                  onSelectionChanged: (set) {
                    notifier.patch(
                      (x) => x.copyWith(themePreference: set.first),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Vurgu Rengi',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in _accentChoices)
                      InkWell(
                        onTap: () => notifier.patch(
                          (x) => x.copyWith(seedColorValue: c.toARGB32()),
                        ),
                        customBorder: const CircleBorder(),
                        child: CircleAvatar(
                          backgroundColor: c,
                          child: s.seedColorValue == c.toARGB32()
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _accentChoices = <Color>[
  Colors.teal,
  Colors.indigo,
  Colors.deepPurple,
  Colors.orange,
  Colors.pink,
  Colors.green,
];

class _DurationMinutePickerTile extends StatelessWidget {
  const _DurationMinutePickerTile({
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lo = AppConstants.minPomodoroDurationMinutes;
    final hi = AppConstants.maxPomodoroDurationMinutes;
    final display = minutes.clamp(lo, hi);

    return InkWell(
      onTap: () => _showMinutePicker(
        context,
        title: label,
        value: display,
        onSelected: onChanged,
      ),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            Text(
              '$display Dk',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showMinutePicker(
  BuildContext context, {
  required String title,
  required int value,
  required ValueChanged<int> onSelected,
}) async {
  final lo = AppConstants.minPomodoroDurationMinutes;
  final hi = AppConstants.maxPomodoroDurationMinutes;
  final initial = value.clamp(lo, hi);
  final controller = FixedExtentScrollController(initialItem: initial - lo);

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final textTheme = Theme.of(ctx).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(
                '$lo–$hi Dakika',
                style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              SizedBox(
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ListWheelScrollView.useDelegate(
                      controller: controller,
                      itemExtent: _pickerItemExtent,
                      physics: const FixedExtentScrollPhysics(),
                      perspective: 0.005,
                      diameterRatio: 1.8,
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: hi - lo + 1,
                        builder: (context, index) {
                          final m = lo + index;
                          return Center(
                            child: Text(
                              '$m Dk',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          );
                        },
                      ),
                    ),
                    IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SizedBox(
                          height: _pickerItemExtent,
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    scheme.outlineVariant.withValues(alpha: 0.85),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: scheme.shadow.withValues(alpha: 0.06),
                                  blurRadius: 6,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final selected = lo + controller.selectedItem;
                      onSelected(selected);
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Tamam'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  ).whenComplete(controller.dispose);
}
