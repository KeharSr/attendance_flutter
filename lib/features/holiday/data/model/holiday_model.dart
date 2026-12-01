import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'holiday_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class HolidayModel {
  const HolidayModel({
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

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    final model = _$HolidayModelFromJson(json);
    if (model.holidayEndDate.isBefore(model.holidayStartDate)) {
      throw const FormatException('Holiday end date precedes its start date.');
    }
    return model;
  }

  Map<String, dynamic> toJson() => _$HolidayModelToJson(this);

  HolidayEntity toEntity() => HolidayEntity(
    id: id,
    organizationId: organizationId,
    holidayName: holidayName,
    holidayStartDate: holidayStartDate,
    holidayEndDate: holidayEndDate,
  );
}
