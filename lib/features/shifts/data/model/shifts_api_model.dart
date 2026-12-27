import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'shifts_api_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ShiftsApiModel {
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

  const ShiftsApiModel({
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

  // from json
  factory ShiftsApiModel.fromJson(Map<String, dynamic> json) =>
      _$ShiftsApiModelFromJson(json);

  // to json
  Map<String, dynamic> toJson() => _$ShiftsApiModelToJson(this);

  // from Entity
  factory ShiftsApiModel.fromEntity(ShiftsEntity entity) {
    return ShiftsApiModel(
      id: entity.id,
      shiftId: entity.shiftId,
      startDate: entity.startDate,
      endDate: entity.endDate,
      shiftName: entity.shiftName,
      shiftStartTime: entity.shiftStartTime,
      shiftEndTime: entity.shiftEndTime,
      workingDays: entity.workingDays,
      allowLateMinutes: entity.allowLateMinutes,
    );
  }

  // to Entity
  ShiftsEntity toEntity() {
    return ShiftsEntity(
      id: id,
      shiftId: shiftId,
      startDate: startDate,
      endDate: endDate,
      shiftName: shiftName,
      shiftStartTime: shiftStartTime,
      shiftEndTime: shiftEndTime,
      workingDays: workingDays,
      allowLateMinutes: allowLateMinutes,
    );
  }
}
