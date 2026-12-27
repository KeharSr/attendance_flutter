// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceModel _$AttendanceModelFromJson(Map<String, dynamic> json) =>
    AttendanceModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      checkIn: json['check_in'] as String,
      checkOut: json['check_out'] as String?,
      workDate: json['work_date'] as String,
      checkInLatitude: (json['check_in_latitude'] as num?)?.toDouble(),
      checkInLongitude: (json['check_in_longitude'] as num?)?.toDouble(),
      checkInAccuracyM: json['check_in_accuracy_m'] as num?,
      checkOutLatitude: (json['check_out_latitude'] as num?)?.toDouble(),
      checkoutLongitude: (json['checkout_longitude'] as num?)?.toDouble(),
      checkoutAccuracyM: (json['checkout_accuracy_m'] as num?)?.toDouble(),
      autoClockedOut: json['auto_clocked_out'] as bool? ?? false,
      lateMinutes: (json['late_minutes'] as num?)?.toInt() ?? 0,
      lateReason: json['late_reason'] as String?,
    );

Map<String, dynamic> _$AttendanceModelToJson(AttendanceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'check_in': instance.checkIn,
      'check_out': instance.checkOut,
      'work_date': instance.workDate,
      'check_in_latitude': instance.checkInLatitude,
      'check_in_longitude': instance.checkInLongitude,
      'check_in_accuracy_m': instance.checkInAccuracyM,
      'check_out_latitude': instance.checkOutLatitude,
      'checkout_longitude': instance.checkoutLongitude,
      'checkout_accuracy_m': instance.checkoutAccuracyM,
      'auto_clocked_out': instance.autoClockedOut,
      'late_minutes': instance.lateMinutes,
      'late_reason': instance.lateReason,
    };
