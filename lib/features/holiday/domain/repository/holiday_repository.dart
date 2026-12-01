import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:dartz/dartz.dart';

abstract interface class IHolidayRepository {
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({
    required String organizationId,
  });
}
