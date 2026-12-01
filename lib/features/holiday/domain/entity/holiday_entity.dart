import 'package:equatable/equatable.dart';

class HolidayEntity extends Equatable {
  const HolidayEntity({
    required this.id,
    required this.organizationId,
    required this.holidayName,
    required this.holidayStartDate,
    required this.holidayEndDate,
  });

  final String id;
  final String organizationId;
  final String holidayName;
  final DateTime holidayStartDate;
  final DateTime holidayEndDate;

  @override
  List<Object?> get props => [
    id,
    organizationId,
    holidayName,
    holidayStartDate,
    holidayEndDate,
  ];
}
