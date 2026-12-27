import 'package:equatable/equatable.dart';

class ShiftsEntity extends Equatable {
  final String id;
  final String shiftId;
  final String startDate;

  /// Null when the shift has no end date.
  final String? endDate;
  final String shiftName;
  final String shiftStartTime;
  final String shiftEndTime;

  /// Day numbers from 0 (Sunday) to 6 (Saturday).
  final List<int> workingDays;
  final num allowLateMinutes;

  const ShiftsEntity({
    required this.id,
    required this.shiftId,
    required this.startDate,
    this.endDate,
    required this.shiftName,
    required this.shiftStartTime,
    required this.shiftEndTime,
    required this.workingDays,
    required this.allowLateMinutes,
  });

  @override
  List<Object?> get props => [
    id,
    shiftId,
    startDate,
    endDate,
    shiftName,
    shiftStartTime,
    shiftEndTime,
    workingDays,
    allowLateMinutes,
  ];
}
