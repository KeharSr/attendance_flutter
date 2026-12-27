import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:attendance_flutter/features/shifts/domain/repository/shifts_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class GetUserShiftsParams extends Equatable {
  final String userId;

  const GetUserShiftsParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class GetUserShiftUsecase
    implements UsecaseWithParams<ShiftsEntity?, GetUserShiftsParams> {
  final IShiftRepository _iShiftRepository;

  GetUserShiftUsecase({required this._iShiftRepository});

  @override
  Future<Either<Failure, ShiftsEntity?>> call(GetUserShiftsParams params) {
    return _iShiftRepository.getMyShifts(userId: params.userId);
  }
}
