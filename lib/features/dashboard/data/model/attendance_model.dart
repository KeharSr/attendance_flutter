import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'attendance_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class AttendanceModel {
  final String id;
  final String userId;
  final String checkIn;
  final String? checkOut;
  final String workDate;

  /// Null when an approved correction created the record.
  final double? checkInLatitude;
  final double? checkInLongitude;
  final num? checkInAccuracyM;
  final double? checkOutLatitude;
  final double? checkoutLongitude;
  final double? checkoutAccuracyM;
  @JsonKey(defaultValue: false)
  final bool autoClockedOut;
  @JsonKey(defaultValue: 0)
  final int lateMinutes;
  final String? lateReason;

  const AttendanceModel({
    required this.id,
    required this.userId,
    required this.checkIn,
    this.checkOut,
    required this.workDate,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInAccuracyM,
    this.checkOutLatitude,
    this.checkoutLongitude,
    this.checkoutAccuracyM,
    this.autoClockedOut = false,
    this.lateMinutes = 0,
    this.lateReason,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceModelToJson(this);

  AttendanceEntity toEntity() {
    return AttendanceEntity(
      id: id,
      userId: userId,
      checkIn: checkIn,
      checkInLatitude: checkInLatitude,
      checkInLongitude: checkInLongitude,
      checkInAccuracyM: checkInAccuracyM,
      workDate: workDate,
      checkoutLatitude: checkOutLatitude,
      checkoutLongitude: checkoutLongitude,
      checkout: checkOut,
      checkoutOutAccuracyM: checkoutAccuracyM,
      autoClockedOut: autoClockedOut,
      lateMinutes: lateMinutes,
      lateReason: lateReason,
    );
  }
}
