import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:equatable/equatable.dart';

class HolidayState extends Equatable {
  const HolidayState({
    this.isLoading = false,
    this.holidays = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final List<HolidayEntity> holidays;
  final String? errorMessage;

  @override
  List<Object?> get props => [isLoading, holidays, errorMessage];
}
