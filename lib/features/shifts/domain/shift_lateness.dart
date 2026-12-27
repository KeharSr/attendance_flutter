import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';

const _nepalOffset = Duration(hours: 5, minutes: 45);

/// The current calendar day in Nepal, whatever the phone's timezone is.
DateTime nepalDate(DateTime now) {
  final nepal = now.toUtc().add(_nepalOffset);
  return DateTime.utc(nepal.year, nepal.month, nepal.day);
}

/// Minutes since the shift started, or 0 when within the allowed late minutes
/// or on a day off. Keep in step with getLateMinutes in the backend, which has
/// the final say.
int shiftLateMinutes(ShiftsEntity? shift, DateTime now) {
  if (shift == null) return 0;
  final nepal = now.toUtc().add(_nepalOffset);
  // The backend counts Sunday as 0; Dart counts it as 7.
  if (!shift.workingDays.contains(nepal.weekday % 7)) return 0;
  final parts = shift.shiftStartTime.split(':').map(int.tryParse).toList();
  if (parts.length < 2 || parts[0] == null || parts[1] == null) return 0;
  final late = nepal.hour * 60 + nepal.minute - (parts[0]! * 60 + parts[1]!);
  return late > shift.allowLateMinutes ? late : 0;
}
