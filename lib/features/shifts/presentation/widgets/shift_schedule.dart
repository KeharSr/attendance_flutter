import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';

enum ShiftStatus { current, upcoming, past }

/// Calendar facts about a shift, worked out from the raw API strings.
class ShiftSchedule {
  ShiftSchedule(this.shift, {required DateTime today})
    : today = DateTime.utc(today.year, today.month, today.day),
      start = _parseDate(shift.startDate),
      end = _parseDate(shift.endDate),
      weekdays = {
        for (final day in shift.workingDays)
          if (day >= 0 && day <= 6) day == 0 ? DateTime.sunday : day,
      };

  final ShiftsEntity shift;
  final DateTime today;
  final DateTime? start;
  final DateTime? end;

  /// Working days as [DateTime.monday] to [DateTime.sunday].
  final Set<int> weekdays;

  ShiftStatus get status {
    if (end != null && end!.isBefore(today)) return ShiftStatus.past;
    if (start != null && start!.isAfter(today)) return ShiftStatus.upcoming;
    return ShiftStatus.current;
  }

  bool get worksToday =>
      status == ShiftStatus.current && weekdays.contains(today.weekday);

  /// Days until the shift starts.
  int? get daysUntilStart => start?.difference(today).inDays;

  /// Days left after today.
  int? get daysLeft => end?.difference(today).inDays;

  /// How much of the shift period has passed, from 0 to 1.
  double? get progress {
    if (start == null || end == null || end!.isBefore(start!)) return null;
    final total = end!.difference(start!).inDays + 1;
    final passed = today.difference(start!).inDays + 1;
    return (passed / total).clamp(0.0, 1.0);
  }

  // Only the calendar date matters. UTC keeps day counts exact.
  static DateTime? _parseDate(String? value) {
    final date = value == null ? null : DateTime.tryParse(value);
    return date == null ? null : DateTime.utc(date.year, date.month, date.day);
  }
}
