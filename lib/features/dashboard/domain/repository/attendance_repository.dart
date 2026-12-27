import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:dartz/dartz.dart';

abstract interface class IAttendanceRepository {
  /// The server refuses a late clock-in without [lateReason].
  Future<Either<Failure, AttendanceEntity>> clockInEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
    String? lateReason,
  });

  Future<Either<Failure, AttendanceEntity>> clockOutEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
  });

  /// Saves why the user was late today. It can only be sent once.
  Future<Either<Failure, AttendanceEntity>> submitLateReason({
    required String reason,
  });

  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance();

  Future<Either<Failure, List<AttendanceEntity>>> getAttendanceHistory({
    required DateTime startDate,
    required DateTime endDate,
  });
}
