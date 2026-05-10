import 'package:intl/intl.dart';

/// Tarih normalizasyonu ve anahtar üretimi (yerel saat dilimi).
abstract final class AppDateUtils {
  static DateTime startOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  static String dayKey(DateTime d) =>
      DateFormat('yyyy-MM-dd').format(startOfDay(d));

  static DateTime parseDayKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return DateTime.now();
    final y = int.tryParse(parts[0]) ?? DateTime.now().year;
    final m = int.tryParse(parts[1]) ?? 1;
    final day = int.tryParse(parts[2]) ?? 1;
    return DateTime(y, m, day);
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Haftanın Pazartesi başlangıcı (yerel).
  static DateTime startOfWeekMonday(DateTime d) {
    final sod = startOfDay(d);
    final weekday = sod.weekday; // Mon=1
    return sod.subtract(Duration(days: weekday - 1));
  }

  static DateTime endOfWeekSunday(DateTime d) =>
      startOfWeekMonday(d).add(const Duration(days: 6));

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month);

  static DateTime endOfMonth(DateTime d) =>
      DateTime(d.year, d.month + 1).subtract(const Duration(days: 1));

  static Iterable<DateTime> daysInRange(DateTime start, DateTime end) sync* {
    var cursor = startOfDay(start);
    final last = startOfDay(end);
    while (!cursor.isAfter(last)) {
      yield cursor;
      cursor = cursor.add(const Duration(days: 1));
    }
  }
}
