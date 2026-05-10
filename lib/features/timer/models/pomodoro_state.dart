import 'package:pomodoro_app/features/timer/models/pomodoro_phase.dart';

class PomodoroState {
  const PomodoroState({
    required this.phase,
    required this.remainingSeconds,
    required this.segmentTotalSeconds,
    required this.isRunning,
    this.workStartedAt,
    this.activeCourseId,
  });

  final PomodoroPhase phase;
  final int remainingSeconds;
  final int segmentTotalSeconds;
  final bool isRunning;
  final DateTime? workStartedAt;
  final String? activeCourseId;

  factory PomodoroState.idle({required int workSeconds}) {
    return PomodoroState(
      phase: PomodoroPhase.idle,
      remainingSeconds: workSeconds,
      segmentTotalSeconds: workSeconds,
      isRunning: false,
    );
  }

  PomodoroState copyWith({
    PomodoroPhase? phase,
    int? remainingSeconds,
    int? segmentTotalSeconds,
    bool? isRunning,
    DateTime? workStartedAt,
    String? activeCourseId,
    bool clearWorkStartedAt = false,
    bool clearCourse = false,
  }) {
    return PomodoroState(
      phase: phase ?? this.phase,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      segmentTotalSeconds: segmentTotalSeconds ?? this.segmentTotalSeconds,
      isRunning: isRunning ?? this.isRunning,
      workStartedAt:
          clearWorkStartedAt ? null : (workStartedAt ?? this.workStartedAt),
      activeCourseId:
          clearCourse ? null : (activeCourseId ?? this.activeCourseId),
    );
  }
}
