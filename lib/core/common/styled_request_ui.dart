import 'package:intl/intl.dart';
import 'package:attendance_flutter/core/common/request_detail_ui.dart';

String styledRequestDate(String value) {
  final date = DateTime.tryParse(value);
  return date == null
      ? (value.isEmpty ? 'Not provided' : value)
      : DateFormat('dd MMM yyyy').format(date);
}

String styledRequestRange(String? start, String? end) {
  if (start == null || start.isEmpty || end == null || end.isEmpty) {
    return 'Not provided';
  }
  return '${requestDisplayTime(start)} – ${requestDisplayTime(end)}';
}

String styledRequestHours(String? start, String? end, {double? hours}) {
  if (hours != null && hours.isFinite && hours >= 0) {
    return '${NumberFormat('0.##').format(hours)} ${hours == 1 ? 'hour' : 'hours'}';
  }
  final duration = requestDisplayDuration(start, end);
  if (duration == null) return 'Not provided';
  return duration
      .replaceAllMapped(
        RegExp(r'(\d+)h'),
        (m) => '${m[1]} ${m[1] == '1' ? 'hour' : 'hours'}',
      )
      .replaceAll('m', ' min');
}

String leaveDaysLabel(DateTime start, DateTime end) {
  final days =
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;
  if (days < 1) return 'Invalid date range';
  return '$days ${days == 1 ? 'day' : 'days'}';
}

/// "07 Dec 2026", "18 – 20 Dec 2026" or "30 Nov – 02 Dec 2026".
String leaveDatesLabel(DateTime start, DateTime end) {
  final full = DateFormat('dd MMM yyyy');
  if (start.year == end.year && start.month == end.month) {
    if (start.day == end.day) return full.format(start);
    return '${DateFormat('dd').format(start)} \u2013 ${full.format(end)}';
  }
  final first = start.year == end.year ? DateFormat('dd MMM') : full;
  return '${first.format(start)} \u2013 ${full.format(end)}';
}
