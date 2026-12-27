import 'package:equatable/equatable.dart';

class AttendanceEntity extends Equatable {
  final String id;
  final String userId;
  final String checkIn;
  final String? checkout;
  final String workDate;

  /// Null when an approved correction created the record.
  final double? checkInLatitude;
  final double? checkInLongitude;
  final num? checkInAccuracyM;
  final double? checkoutLatitude;
  final double? checkoutLongitude;
  final double? checkoutOutAccuracyM;

  /// True when the system clocked the user out at their shift end time.
  final bool autoClockedOut;

  /// Minutes after the shift start, or 0 when on time.
  final int lateMinutes;
  final String? lateReason;

  const AttendanceEntity({
    required this.id,
    required this.userId,
    required this.checkIn,
    this.checkout,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInAccuracyM,
    required this.workDate,
    this.checkoutLatitude,
    this.checkoutLongitude,
    this.checkoutOutAccuracyM,
    this.autoClockedOut = false,
    this.lateMinutes = 0,
    this.lateReason,
  });

  bool get needsLateReason =>
      lateMinutes > 0 && (lateReason?.trim().isEmpty ?? true);

  /// Work dates are calendar dates; do not shift them into another timezone.
  bool isForDate(DateTime date) {
    final recordedDate = DateTime.tryParse(workDate);
    return recordedDate != null &&
        recordedDate.year == date.year &&
        recordedDate.month == date.month &&
        recordedDate.day == date.day;
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    checkIn,
    checkout,
    workDate,
    checkInLatitude,
    checkInLongitude,
    checkInAccuracyM,
    workDate,
    checkoutLatitude,
    autoClockedOut,
    lateMinutes,
    lateReason,
  ];
}
