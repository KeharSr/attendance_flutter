// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayModel _$HolidayModelFromJson(Map<String, dynamic> json) => HolidayModel(
  id: json['id'] as String,
  organizationId: json['organization_id'] as String,
  holidayName: json['holiday_name'] as String,
  holidayStartDate: DateTime.parse(json['holiday_start_date'] as String),
  holidayEndDate: DateTime.parse(json['holiday_end_date'] as String),
);

Map<String, dynamic> _$HolidayModelToJson(HolidayModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'organization_id': instance.organizationId,
      'holiday_name': instance.holidayName,
      'holiday_start_date': instance.holidayStartDate.toIso8601String(),
      'holiday_end_date': instance.holidayEndDate.toIso8601String(),
    };
