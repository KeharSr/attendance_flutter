String requestDisplayTime(String? value, {String fallback = 'Not requested'}) {
  if (value == null || value.trim().isEmpty) return fallback;
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$')
      .firstMatch(value.trim());
  if (match == null) return value;
  final hour = int.parse(match[1]!);
  final minute = int.parse(match[2]!);
  if (hour > 23 || minute > 59) return value;
  return '${hour % 12 == 0 ? 12 : hour % 12}:${match[2]} ${hour < 12 ? 'AM' : 'PM'}';
}

String? requestDisplayDuration(String? start, String? end) {
  int? minutes(String? value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$')
        .firstMatch(value ?? '');
    if (match == null) return null;
    final hour = int.parse(match[1]!);
    final minute = int.parse(match[2]!);
    return hour < 24 && minute < 60 ? hour * 60 + minute : null;
  }

  final from = minutes(start);
  final to = minutes(end);
  if (from == null || to == null) return null;
  final total = (to - from + 1440) % 1440;
  final hours = total ~/ 60;
  final remainder = total % 60;
  return [
    if (hours > 0) '${hours}h',
    if (remainder > 0 || hours == 0) '${remainder}m',
  ].join(' ');
}
