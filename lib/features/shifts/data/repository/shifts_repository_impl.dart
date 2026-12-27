import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/shifts/data/abstract_shift_data_source.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:attendance_flutter/features/shifts/domain/repository/shifts_repository.dart';
import 'package:dartz/dartz.dart';

class ShiftsRepositoryImpl implements IShiftRepository {
  final IShiftDataSource _shiftsDataSource;

  ShiftsRepositoryImpl({required this._shiftsDataSource});

  @override
  Future<Either<Failure, ShiftsEntity?>> getMyShifts({
    required String userId,
  }) async {
    try {
      final result = await _shiftsDataSource.getShiftData(userId: userId);
      return Right(result?.toEntity());
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to load your shift. Please try again.'),
      );
    }
  }
}
