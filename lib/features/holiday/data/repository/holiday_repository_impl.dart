import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/holiday/data/data_source/abstract_holiday_data_source.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/domain/repository/holiday_repository.dart';
import 'package:dartz/dartz.dart';

class HolidayRepositoryImpl implements IHolidayRepository {
  const HolidayRepositoryImpl({required this._dataSource});
  final IHolidayDataSource _dataSource;

  @override
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({
    required String organizationId,
  }) async {
    try {
      final models = await _dataSource.getHolidays(
        organizationId: organizationId,
      );
      final holidays = models.map((model) => model.toEntity()).toList()
        ..sort((a, b) => a.holidayStartDate.compareTo(b.holidayStartDate));
      return Right(List.unmodifiable(holidays));
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to load holidays. Please try again.'),
      );
    }
  }
}
