import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/domain/repository/holiday_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class GetHolidaysParams extends Equatable {
  const GetHolidaysParams({required this.organizationId});
  final String organizationId;

  @override
  List<Object?> get props => [organizationId];
}

class GetHolidaysUsecase
    implements UsecaseWithParams<List<HolidayEntity>, GetHolidaysParams> {
  const GetHolidaysUsecase({required this._repository});
  final IHolidayRepository _repository;

  @override
  Future<Either<Failure, List<HolidayEntity>>> call(GetHolidaysParams params) {
    final id = params.organizationId.trim();
    if (id.isEmpty) {
      return Future.value(
        const Left(
          ServerFailure(
            message: 'Your organization is unavailable. Please sign in again.',
          ),
        ),
      );
    }
    return _repository.getHolidays(organizationId: id);
  }
}
