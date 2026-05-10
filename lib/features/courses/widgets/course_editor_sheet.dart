import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/core/utils/duration_format_utils.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/features/courses/course_icon_set.dart';
import 'package:pomodoro_app/features/courses/models/course.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:uuid/uuid.dart';

class CourseEditorSheet extends ConsumerStatefulWidget {
  const CourseEditorSheet({super.key, this.course});

  final Course? course;

  @override
  ConsumerState<CourseEditorSheet> createState() =>
      _CourseEditorSheetState();
}

class _CourseEditorSheetState extends ConsumerState<CourseEditorSheet> {
  TextEditingController? _name;
  TextEditingController? _daily;
  TextEditingController? _weekly;
  TextEditingController? _dailyQuestions;
  TextEditingController? _weeklyQuestions;
  Color _color = Colors.teal;
  IconData _icon = Icons.book_outlined;

  static const _palette = <Color>[
    Colors.white,
    Colors.deepOrange,
    Colors.amber,
    Colors.lightGreen,
    Colors.lightBlue,
    Colors.deepPurple,
    Colors.pinkAccent,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.brown,
    Colors.grey,
  ];

  void _disposeControllers() {
    _name?.dispose();
    _daily?.dispose();
    _weekly?.dispose();
    _dailyQuestions?.dispose();
    _weeklyQuestions?.dispose();
    _name = null;
    _daily = null;
    _weekly = null;
    _dailyQuestions = null;
    _weeklyQuestions = null;
  }

  void _initControllers() {
    _disposeControllers();
    final c = widget.course;
    _name = TextEditingController(text: c?.name ?? '');
    _daily = TextEditingController(
      text: c != null && c.dailyGoalMinutes > 0
          ? '${c.dailyGoalMinutes}'
          : '',
    );
    _weekly = TextEditingController(
      text: c != null && c.weeklyGoalMinutes > 0
          ? '${c.weeklyGoalMinutes}'
          : '',
    );
    _dailyQuestions = TextEditingController(
      text: c != null && c.dailyQuestionGoal > 0
          ? '${c.dailyQuestionGoal}'
          : '',
    );
    _weeklyQuestions = TextEditingController(
      text: c != null && c.weeklyQuestionGoal > 0
          ? '${c.weeklyQuestionGoal}'
          : '',
    );
    _color = c?.color ?? Colors.teal;
    final cp = c?.iconCodePoint ?? Icons.book_outlined.codePoint;
    var resolved = Icons.book_outlined;
    for (final i in CourseIconSet.icons) {
      if (i.codePoint == cp) {
        resolved = i;
        break;
      }
    }
    _icon = resolved;
  }

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  @override
  void reassemble() {
    super.reassemble();
    _initControllers();
  }

  @override
  Widget build(BuildContext context) {
    final nameCtrl = _name;
    final dailyCtrl = _daily;
    final weeklyCtrl = _weekly;
    final dailyQCtrl = _dailyQuestions;
    final weeklyQCtrl = _weeklyQuestions;
    if (nameCtrl == null ||
        dailyCtrl == null ||
        weeklyCtrl == null ||
        dailyQCtrl == null ||
        weeklyQCtrl == null) {
      return const SizedBox.shrink();
    }

    final svc = ref.read(courseStorageProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final dMin = int.tryParse(dailyCtrl.text.trim()) ?? 0;
    final wMin = int.tryParse(weeklyCtrl.text.trim()) ?? 0;
    final dQ = int.tryParse(dailyQCtrl.text.trim()) ?? 0;
    final wQ = int.tryParse(weeklyQCtrl.text.trim()) ?? 0;

    final autoWeeklyMin =
        dMin > 0 && wMin == 0 ? dMin * AppConstants.studyWeekWorkdays : null;
    final autoWeeklyQ =
        dQ > 0 && wQ == 0 ? dQ * AppConstants.studyWeekWorkdays : null;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 8,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.course == null ? 'Yeni Ders' : 'Dersi Düzenle',
                  style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Ders Adı',
              ),
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(
              'Renk',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final col in _palette)
                  InkWell(
                    onTap: () => setState(() => _color = col),
                    customBorder: const CircleBorder(),
                    child: CircleAvatar(
                      backgroundColor: col,
                      foregroundColor: col.computeLuminance() > 0.55
                          ? Colors.black87
                          : Colors.white,
                      child: _color == col
                          ? Icon(
                              Icons.check,
                              color: col.computeLuminance() > 0.55
                                  ? Colors.black87
                                  : Colors.white,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Sembol',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: CourseIconSet.icons.length,
              itemBuilder: (context, index) {
                final ic = CourseIconSet.icons[index];
                final sel = ic.codePoint == _icon.codePoint;
                return InkWell(
                  onTap: () => setState(() => _icon = ic),
                  customBorder: const CircleBorder(),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sel
                          ? scheme.primaryContainer.withValues(alpha: 0.7)
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.5,
                            ),
                      border: Border.all(
                        color: sel ? scheme.primary : scheme.outlineVariant,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      ic,
                      color: sel ? scheme.primary : scheme.onSurfaceVariant,
                      size: 22,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Süre Hedefleri (Dk)',
              style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Yalnızca günlük veya yalnızca haftalık girebilirsin; günlük girilince haftalık otomatik hesaplanır (×${AppConstants.studyWeekWorkdays} iş günü). Haftalık girersen günlük bölünmez.',
              style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: dailyCtrl,
              decoration: const InputDecoration(
                labelText: 'Günlük Süre (İsteğe Bağlı)',
                hintText: 'Boş bırakılabilir',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: weeklyCtrl,
              decoration: const InputDecoration(
                labelText: 'Haftalık Süre (İsteğe Bağlı)',
                hintText: 'Boş bırakılabilir',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            if (autoWeeklyMin != null) ...[
              const SizedBox(height: 4),
              Text(
                'Haftalık otomatik: '
                '${DurationFormatUtils.humanReadableMinutes(autoWeeklyMin)}',
                style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Soru Hedefleri',
              style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'İstersen günlük veya haftalık soru sayısı; günlük girilince haftalık otomatik (×${AppConstants.studyWeekWorkdays}).',
              style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: dailyQCtrl,
              decoration: const InputDecoration(
                labelText: 'Günlük Soru (İsteğe Bağlı)',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: weeklyQCtrl,
              decoration: const InputDecoration(
                labelText: 'Haftalık Soru (İsteğe Bağlı)',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            if (autoWeeklyQ != null) ...[
              const SizedBox(height: 4),
              Text(
                'Haftalık soru otomatik: $autoWeeklyQ',
                style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                var outDaily = dMin;
                var outWeekly = wMin;
                if (wMin > 0 && dMin == 0) {
                  outDaily = 0;
                  outWeekly = wMin;
                } else if (dMin > 0 && wMin == 0) {
                  outDaily = dMin;
                  outWeekly = dMin * AppConstants.studyWeekWorkdays;
                } else {
                  outDaily = dMin;
                  outWeekly = wMin;
                }

                var outDailyQ = dQ;
                var outWeeklyQ = wQ;
                if (wQ > 0 && dQ == 0) {
                  outDailyQ = 0;
                  outWeeklyQ = wQ;
                } else if (dQ > 0 && wQ == 0) {
                  outDailyQ = dQ;
                  outWeeklyQ = dQ * AppConstants.studyWeekWorkdays;
                } else {
                  outDailyQ = dQ;
                  outWeeklyQ = wQ;
                }

                final hasTime = outDaily > 0 || outWeekly > 0;
                final hasQuestions = outDailyQ > 0 || outWeeklyQ > 0;
                if (!hasTime && !hasQuestions) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'En az süre veya soru hedeflerinden birini gir.',
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: scheme.error,
                    ),
                  );
                  return;
                }

                await _save(
                  svc,
                  name,
                  outDaily,
                  outWeekly,
                  outDailyQ,
                  outWeeklyQ,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(
    CourseStorageService svc,
    String name,
    int dailyMin,
    int weeklyMin,
    int dailyQ,
    int weeklyQ,
  ) async {
    final existing = widget.course;
    if (existing == null) {
      final course = Course(
        id: const Uuid().v4(),
        name: name,
        colorValue: _color.toARGB32(),
        dailyGoalMinutes: dailyMin,
        weeklyGoalMinutes: weeklyMin,
        createdAt: AppDateUtils.startOfDay(DateTime.now()),
        iconCodePoint: _icon.codePoint,
        dailyQuestionGoal: dailyQ,
        weeklyQuestionGoal: weeklyQ,
      );
      await svc.save(course);
      ref.read(selectedCourseProvider.notifier).state = course;
      return;
    }

    await svc.save(
      existing.copyWith(
        name: name,
        colorValue: _color.toARGB32(),
        dailyGoalMinutes: dailyMin,
        weeklyGoalMinutes: weeklyMin,
        iconCodePoint: _icon.codePoint,
        dailyQuestionGoal: dailyQ,
        weeklyQuestionGoal: weeklyQ,
      ),
    );
  }
}
