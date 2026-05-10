/// `intl` yerel tarih verisine ihtiyaç duymadan Türkçe tarih metinleri üretir.
/// [`initializeDateFormatting`] olmadan güvenle kullanılabilir.
abstract final class TurkishDateFormats {
  static const _monthsLong = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const _monthsShort = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  /// Pazartesi = 1 … Pazar = 7 (`DateTime.weekday`).
  static const _weekdaysLong = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  static const _weekdaysShortChart = [
    'Pt',
    'Sa',
    'Ça',
    'Pe',
    'Cu',
    'Ct',
    'Pz',
  ];

  /// Örn. `5 Şubat 2026, Salı`
  static String fullDate(DateTime d) {
    final month = _monthsLong[d.month - 1];
    final wd = _weekdaysLong[d.weekday - 1];
    return '${d.day} $month ${d.year}, $wd';
  }

  /// Örn. `5 Şub`
  static String monthDay(DateTime d) {
    return '${d.day} ${_monthsShort[d.month - 1]}';
  }

  /// Örn. `Şubat 2026`
  static String monthYear(DateTime d) {
    return '${_monthsLong[d.month - 1]} ${d.year}';
  }

  /// Grafik ekseni için kısa gün etiketi (Pt … Pz).
  static String shortWeekday(DateTime d) {
    return _weekdaysShortChart[d.weekday - 1];
  }
}
