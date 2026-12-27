import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/repository/attendance_repository.dart';
import 'package:dartz/dartz.dart';

/// Saves why the user was late today. The parameter is the reason.
class SubmitLateReasonUsecase
    implements UsecaseWithParams<AttendanceEntity, String> {
  final IAttendanceRepository _iAttendanceRepository;

  SubmitLateReasonUsecase({required this._iAttendanceRepository});

  @override
  Future<Either<Failure, AttendanceEntity>> call(String reason) =>
      _iAttendanceRepository.submitLateReason(reason: reason);
}
