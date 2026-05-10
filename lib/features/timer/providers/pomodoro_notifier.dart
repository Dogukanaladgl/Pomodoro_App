import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro_app/core/notifications/notification_service.dart';
import 'package:pomodoro_app/core/providers/storage_providers.dart';
import 'package:pomodoro_app/core/utils/app_date_utils.dart';
import 'package:pomodoro_app/features/courses/providers/course_providers.dart';
import 'package:pomodoro_app/features/courses/services/course_storage_service.dart';
import 'package:pomodoro_app/features/motivation/models/focus_tree_state.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_logic.dart';
import 'package:pomodoro_app/features/motivation/services/focus_tree_storage_service.dart';
import 'package:pomodoro_app/features/planner/services/plan_storage_service.dart';
import 'package:pomodoro_app/features/settings/models/user_settings.dart';
import 'package:pomodoro_app/features/settings/providers/user_settings_notifier.dart';
import 'package:pomodoro_app/features/timer/models/pomodoro_phase.dart';
import 'package:pomodoro_app/features/timer/models/pomodoro_state.dart';
import 'package:pomodoro_app/features/timer/models/study_session.dart';
import 'package:pomodoro_app/features/timer/services/session_storage_service.dart';
import 'package:vibration/vibration.dart';

class PomodoroNotifier extends Notifier<PomodoroState> {
  Timer? _timer;

  @override
  PomodoroState build() {
    ref.onDispose(() => _timer?.cancel());

    ref.listen<UserSettings>(
      userSettingsNotifierProvider,
      (_, next) => onSettingsChanged(next),
    );

    final settings = ref.read(userSettingsNotifierProvider);
    return PomodoroState.idle(
      workSeconds: settings.workDurationMinutes * 60,
    );
  }

  void onSettingsChanged(UserSettings settings) {
    final s = state;
    if (s.phase == PomodoroPhase.idle && !s.isRunning) {
      final ws = settings.workDurationMinutes * 60;
      state = s.copyWith(
        remainingSeconds: ws,
        segmentTotalSeconds: ws,
      );
    }
  }

  void start() {
    final course = ref.read(selectedCourseProvider);
    if (course == null) return;

    final settings = ref.read(userSettingsNotifierProvider);
    final workSeconds = settings.workDurationMinutes * 60;

    _timer?.cancel();
    state = PomodoroState(
      phase: PomodoroPhase.work,
      remainingSeconds: workSeconds,
      segmentTotalSeconds: workSeconds,
      isRunning: true,
      workStartedAt: DateTime.now(),
      activeCourseId: course.id,
    );
    _startTicker();
  }

  void pause() {
    if (!state.isRunning) return;
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    final s = state;
    if (s.isRunning) return;
    if (s.phase == PomodoroPhase.idle) return;
    state = s.copyWith(isRunning: true);
    _startTicker();
  }

  void stop() {
    _timer?.cancel();
    final settings = ref.read(userSettingsNotifierProvider);
    state = PomodoroState.idle(
      workSeconds: settings.workDurationMinutes * 60,
    );
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    final s = state;
    if (!s.isRunning) return;

    if (s.remainingSeconds <= 1) {
      _timer?.cancel();
      unawaited(_handleSegmentComplete());
      return;
    }

    state = s.copyWith(remainingSeconds: s.remainingSeconds - 1);
  }

  Future<void> _handleSegmentComplete() async {
    final s = state;
    final settings = ref.read(userSettingsNotifierProvider);

    if (s.phase == PomodoroPhase.work) {
      await _finishWorkPhase(settings);
      final breakSec = settings.breakDurationMinutes * 60;
      state = PomodoroState(
        phase: PomodoroPhase.breakTime,
        remainingSeconds: breakSec,
        segmentTotalSeconds: breakSec,
        isRunning: true,
        workStartedAt: null,
        activeCourseId: null,
      );
      _startTicker();
      return;
    }

    if (s.phase == PomodoroPhase.breakTime) {
      await _signalBreakComplete(settings);
      state = PomodoroState.idle(
        workSeconds: settings.workDurationMinutes * 60,
      );
    }
  }

  Future<void> _finishWorkPhase(UserSettings settings) async {
    final courseId = state.activeCourseId ?? ref.read(selectedCourseProvider)?.id;
    if (courseId == null) return;

    final sessionSvc = ref.read(sessionStorageProvider);
    final planSvc = ref.read(planStorageProvider);
    final courseSvc = ref.read(courseStorageProvider);
    final focusSvc = ref.read(focusTreeStorageProvider);

    final course = courseSvc.getById(courseId);
    final started = state.workStartedAt ?? DateTime.now();
    final now = DateTime.now();
    final workMinutes = settings.workDurationMinutes;

    final session = StudySession(
      id: sessionSvc.newId(),
      courseId: courseId,
      title: course != null ? 'Pomodoro — ${course.name}' : 'Pomodoro',
      startedAt: started,
      endedAt: now,
      durationMinutes: workMinutes,
      sessionType: SessionType.work,
      completed: true,
    );

    await sessionSvc.add(session);

    await planSvc.addCompletedMinutes(
      day: now,
      courseId: courseId,
      minutes: workMinutes,
      fallbackPlannedFromCourseDaily: course?.dailyGoalMinutes ?? workMinutes,
    );

    await _persistFocusTree(
      focusSvc,
      sessionSvc,
      planSvc,
      courseSvc,
      now,
    );

    await _signalWorkComplete(settings);
  }

  Future<void> _persistFocusTree(
    FocusTreeStorageService focusSvc,
    SessionStorageService sessionSvc,
    PlanStorageService planSvc,
    CourseStorageService courseSvc,
    DateTime day,
  ) async {
    final completed = sessionSvc.completedWorkMinutesForDay(day);
    final plans = planSvc.plansForDay(day);
    final courses = courseSvc.getAll();
    final goal = FocusTreeLogic.dailyGoalMinutes(
      todayPlans: plans,
      courses: courses,
    );
    final percent = FocusTreeLogic.progressPercent(completed, goal);
    final level = FocusTreeLogic.levelFromPercent(percent);
    final water = sessionSvc.completedPomodorosForDay(day);

    await focusSvc.save(
      FocusTreeState(
        dateKey: AppDateUtils.dayKey(day),
        progressPercent: percent,
        level: level,
        totalWaterCount: water,
      ),
    );
  }

  Future<void> _signalWorkComplete(UserSettings settings) async {
    if (settings.alarmEnabled) {
      await NotificationService.instance.showWorkComplete();
    }
    await _maybeVibrate(settings);
  }

  Future<void> _signalBreakComplete(UserSettings settings) async {
    if (settings.alarmEnabled) {
      await NotificationService.instance.showBreakComplete();
    }
    await _maybeVibrate(settings);
  }

  Future<void> _maybeVibrate(UserSettings settings) async {
    if (!settings.vibrationEnabled) return;
    final has = await Vibration.hasVibrator();
    if (has == true) {
      Vibration.vibrate(duration: 420);
    }
  }
}

final pomodoroNotifierProvider =
    NotifierProvider<PomodoroNotifier, PomodoroState>(
  PomodoroNotifier.new,
);
