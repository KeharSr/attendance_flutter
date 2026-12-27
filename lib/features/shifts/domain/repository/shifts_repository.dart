import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:dartz/dartz.dart';

abstract class IShiftRepository {
  /// Null when the user has no shift.
  Future<Either<Failure, ShiftsEntity?>> getMyShifts({required String userId});
}
