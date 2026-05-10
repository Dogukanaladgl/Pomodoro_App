import 'package:hive/hive.dart';

/// Eski / bozuk kayıtlarda alan `null` veya farklı `num` türü olabildiği için güvenli dönüştürme.
abstract final class HiveFieldRead {
  static int intOr(
    Map<int, dynamic> fields,
    int key, {
    int fallback = 0,
  }) {
    final v = fields[key];
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return fallback;
  }

  static double doubleOr(
    Map<int, dynamic> fields,
    int key, {
    double fallback = 0,
  }) {
    final v = fields[key];
    if (v == null) return fallback;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is num) return v.toDouble();
    return fallback;
  }

  static String stringOr(
    Map<int, dynamic> fields,
    int key, {
    String fallback = '',
  }) {
    final v = fields[key];
    if (v is String) return v;
    return fallback;
  }

  static DateTime? dateTimeOrNull(Map<int, dynamic> fields, int key) {
    final v = fields[key];
    if (v is DateTime) return v;
    return null;
  }

  static bool boolOr(
    Map<int, dynamic> fields,
    int key, {
    bool fallback = false,
  }) {
    final v = fields[key];
    if (v is bool) return v;
    return fallback;
  }

  static Map<int, dynamic> readFieldMap(BinaryReader reader) {
    final numOfFields = reader.readByte();
    return {
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
  }

  static T enumByIndexOr<T extends Enum>(
    List<T> values,
    int index, {
    required T fallback,
  }) {
    if (index < 0 || index >= values.length) return fallback;
    return values[index];
  }
}
