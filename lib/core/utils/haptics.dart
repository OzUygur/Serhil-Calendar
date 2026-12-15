import 'package:flutter/services.dart';

/// Centralised haptic feedback so every gesture feels consistent.
abstract final class Haptics {
  static Future<void> tap() => HapticFeedback.selectionClick();
  static Future<void> success() => HapticFeedback.mediumImpact();
  static Future<void> drag() => HapticFeedback.lightImpact();
  static Future<void> heavy() => HapticFeedback.heavyImpact();
}

/// Calendar helpers.
abstract final class Dates {
  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  static bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  static DateTime startOfWeek(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
  static DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n, d.hour, d.minute);
  static bool isWeekend(DateTime d) => d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

  /// Snap to a 15-minute grid.
  static DateTime snap(DateTime t, {int minutes = 15}) {
    final m = (t.minute / minutes).round() * minutes;
    return DateTime(t.year, t.month, t.day, t.hour, m);
  }
}
