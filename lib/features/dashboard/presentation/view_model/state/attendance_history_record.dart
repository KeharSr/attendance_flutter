import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';

enum AttendanceHistoryStatus { present, inProgress, missing }

class AttendanceHistoryRecord {
  AttendanceHistoryRecord(this.attendance, {required DateTime now})
    : today = DateTime(now.year, now.month, now.day);

  final AttendanceEntity attendance;
  final DateTime today;

  DateTime? get checkIn =>
      DateTimeUtils.parseBackendDateTime(attendance.checkIn);
  DateTime? get checkOut =>
      DateTimeUtils.parseBackendDateTime(attendance.checkout);

  // A work date identifies a calendar day; converting its timezone can shift it.
  DateTime? get date {
    final value = DateTime.tryParse(attendance.workDate);
    return value == null ? null : DateTime(value.year, value.month, value.day);
  }

  Duration? get worked {
    final start = checkIn;
    final end = checkOut;
    if (start == null || end == null || end.isBefore(start)) return null;
    return end.difference(start);
  }

  /// Orders by work date, then clock-in time. Unreadable dates go last.
  static int compare(
    AttendanceHistoryRecord a,
    AttendanceHistoryRecord b, {
    required bool latestFirst,
  }) {
    int order(DateTime? first, DateTime? second) {
      if (first == null || second == null) {
        return (first == null ? 1 : 0) - (second == null ? 1 : 0);
      }
      return latestFirst ? second.compareTo(first) : first.compareTo(second);
    }

    final byDate = order(a.date, b.date);
    return byDate != 0 ? byDate : order(a.checkIn, b.checkIn);
  }

  AttendanceHistoryStatus get status {
    if (worked != null) return AttendanceHistoryStatus.present;
    if (checkIn != null && checkOut == null && date == today) {
      return AttendanceHistoryStatus.inProgress;
    }
    return AttendanceHistoryStatus.missing;
  }
}
