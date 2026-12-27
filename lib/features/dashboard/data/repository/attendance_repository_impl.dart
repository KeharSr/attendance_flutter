import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/data/data_source/attendance_data_source.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/repository/attendance_repository.dart';
import 'package:dartz/dartz.dart';

class AttendanceRepositoryImpl implements IAttendanceRepository {
  final AttendanceDataSource _attendanceDataSource;

  AttendanceRepositoryImpl({required this._attendanceDataSource});

  @override
  Future<Either<Failure, AttendanceEntity>> clockInEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
    String? lateReason,
  }) async {
    try {
      final result = await _attendanceDataSource.clockIn(
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
        lateReason: lateReason,
      );

      final resultToEntity = result.toEntity();

      return Right((resultToEntity));
    } on ApiException catch (error) {
      if (error.data case {
        'data': {
          'code': 'LATE_REASON_REQUIRED',
          'late_minutes': final int lateMinutes,
        },
      }) {
        return Left(
          LateReasonRequiredFailure(
            message: error.message,
            lateMinutes: lateMinutes,
          ),
        );
      }
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> clockOutEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
  }) async {
    try {
      final result = await _attendanceDataSource.clockOut(
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
      );

      final resultToEntity = result.toEntity();

      return Right((resultToEntity));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> submitLateReason({
    required String reason,
  }) async {
    try {
      final result = await _attendanceDataSource.submitLateReason(
        reason: reason,
      );
      return Right(result.toEntity());
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to save the reason. Please try again.'),
      );
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance() async {
    try {
      final result = await _attendanceDataSource.fetchTodayAttendance();
      final resultToEntity = result?.toEntity();
      return Right(resultToEntity);
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(
          message: "Unable to load today's attendance. Please try again.",
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<AttendanceEntity>>> getAttendanceHistory({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final records = await _attendanceDataSource.fetchAttendanceHistory(
        startDate: startDate,
        endDate: endDate,
      );
      return Right(records.map((record) => record.toEntity()).toList());
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(
          message: 'Unable to load attendance history. Please try again.',
        ),
      );
    }
  }
}
