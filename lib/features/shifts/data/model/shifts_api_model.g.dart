// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shifts_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShiftsApiModel _$ShiftsApiModelFromJson(Map<String, dynamic> json) =>
    ShiftsApiModel(
      id: json['id'] as String,
      shiftId: json['shift_id'] as String,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String?,
      shiftName: json['shift_name'] as String,
      shiftStartTime: json['shift_start_time'] as String,
      shiftEndTime: json['shift_end_time'] as String,
      workingDays: (json['working_days'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      allowLateMinutes: json['allow_late_minutes'] as num,
    );

Map<String, dynamic> _$ShiftsApiModelToJson(ShiftsApiModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shift_id': instance.shiftId,
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'shift_name': instance.shiftName,
      'shift_start_time': instance.shiftStartTime,
      'shift_end_time': instance.shiftEndTime,
      'working_days': instance.workingDays,
      'allow_late_minutes': instance.allowLateMinutes,
    };
