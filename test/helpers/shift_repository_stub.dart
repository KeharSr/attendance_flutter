import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:attendance_flutter/features/shifts/domain/repository/shifts_repository.dart';
import 'package:dartz/dartz.dart';

class StubShiftRepository implements IShiftRepository {
  StubShiftRepository([this.result = const Right(null)]);

  Either<Failure, ShiftsEntity?> result;

  @override
  Future<Either<Failure, ShiftsEntity?>> getMyShifts({
    required String userId,
  }) async => result;
}
