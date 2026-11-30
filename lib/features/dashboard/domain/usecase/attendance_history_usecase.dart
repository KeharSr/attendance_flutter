import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/repository/attendance_repository.dart';
import 'package:dartz/dartz.dart';

class AttendanceHistoryUsecase
    implements UsecaseWithParams<List<AttendanceEntity>, DateTime> {
  const AttendanceHistoryUsecase({required this._repository});

  final IAttendanceRepository _repository;

  @override
  Future<Either<Failure, List<AttendanceEntity>>> call(DateTime month) =>
      _repository.getAttendanceHistory(
        startDate: DateTime(month.year, month.month),
        endDate: DateTime(month.year, month.month + 1, 0),
      );
}
