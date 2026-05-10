/// Uygulama genel sabitleri (magic number yok).
abstract final class AppConstants {
  static const String appTitle = 'Focus Pomodoro';

  static const int defaultWorkMinutes = 25;
  static const int defaultBreakMinutes = 5;

  /// Günlük süreden haftalık süre türetilirken kullanılan iş günü sayısı (ör. sadece günlük girildiğinde).
  static const int studyWeekWorkdays = 5;

  /// Pomodoro çalışma ve mola süreleri (dakika) — üst sınır 3 saat.
  static const int minPomodoroDurationMinutes = 1;
  static const int maxPomodoroDurationMinutes = 180;

  static const double cardRadius = 16;
  static const double cardElevation = 2;
  static const double paddingMd = 16;
  static const double paddingSm = 8;

  static const int focusTreeLevelSprout = 1;
  static const int focusTreeLevelGrow = 2;
  static const int focusTreeLevelLeaves = 3;
  static const int focusTreeLevelFull = 4;

  static const double focusMilestone25 = 25;
  static const double focusMilestone50 = 50;
  static const double focusMilestone75 = 75;
  static const double focusMilestone100 = 100;

  static const int notificationWorkId = 9001;
  static const int notificationBreakId = 9002;
  static const String notificationChannelId = 'pomodoro_timer';
  static const String notificationChannelName = 'Pomodoro zamanlayıcı';
}
