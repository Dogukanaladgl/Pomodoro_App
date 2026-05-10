/// MM:SS ve okunabilir süre formatları.
abstract final class DurationFormatUtils {
  static String mmSs(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  static String humanReadableMinutes(int minutes) {
    if (minutes <= 0) return '0 dk';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '$m dk';
    if (m == 0) return '$h sa';
    return '$h sa $m dk';
  }
}
