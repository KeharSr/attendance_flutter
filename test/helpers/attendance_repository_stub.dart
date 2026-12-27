import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/repository/attendance_repository.dart';
import 'package:dartz/dartz.dart';

class StubAttendanceRepository implements IAttendanceRepository {
  Either<Failure, AttendanceEntity?> result = const Right(null);
  Future<Either<Failure, AttendanceEntity?>> Function()? onFetch;
  int fetches = 0;
  Either<Failure, List<AttendanceEntity>> historyResult = const Right([]);
  final historyRanges = <(DateTime, DateTime)>[];
  Future<Either<Failure, List<AttendanceEntity>>> Function(DateTime, DateTime)?
  onHistory;

  @override
  Future<Either<Failure, List<AttendanceEntity>>> getAttendanceHistory({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    historyRanges.add((startDate, endDate));
    return onHistory == null
        ? historyResult
        : await onHistory!(startDate, endDate);
  }

  @override
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance() async {
    fetches++;
    return onFetch == null ? result : await onFetch!();
  }

  Either<Failure, AttendanceEntity>? lateReasonResult;
  final lateReasons = <String>[];

  @override
  Future<Either<Failure, AttendanceEntity>> submitLateReason({
    required String reason,
  }) async {
    lateReasons.add(reason);
    return lateReasonResult!;
  }

  Either<Failure, AttendanceEntity>? clockInResult;
  int clockIns = 0;
  final clockInReasons = <String?>[];
  bool requiresLateReason = false;

  @override
  Future<Either<Failure, AttendanceEntity>> clockInEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
    String? lateReason,
  }) async {
    clockInReasons.add(lateReason);
    if (requiresLateReason && lateReason == null) {
      return const Left(
        LateReasonRequiredFailure(message: 'Add a reason', lateMinutes: 25),
      );
    }
    clockIns++;
    return clockInResult ?? (throw UnimplementedError());
  }

  @override
  Future<Either<Failure, AttendanceEntity>> clockOutEvent({
    required double latitude,
    required double longitude,
    required num accuracy,
  }) => throw UnimplementedError();
}
