import 'package:attendance_flutter/features/shifts/data/model/shifts_api_model.dart';

abstract class IShiftDataSource {
  /// Null when the user has no shift.
  Future<ShiftsApiModel?> getShiftData({required String userId});
}
