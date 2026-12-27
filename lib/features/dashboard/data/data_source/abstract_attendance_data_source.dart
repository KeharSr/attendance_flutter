import 'package:attendance_flutter/features/dashboard/data/model/attendance_model.dart';

abstract interface class IAttendanceDataSource {
  Future<AttendanceModel> clockIn({
    required double latitude,
    required double longitude,
    required num accuracy,
    String? lateReason,
  });

  Future<AttendanceModel> clockOut({
    required double latitude,
    required double longitude,
    required num accuracy,
  });

  Future<AttendanceModel> submitLateReason({required String reason});

  Future<AttendanceModel?> fetchTodayAttendance();

  Future<List<AttendanceModel>> fetchAttendanceHistory({
    required DateTime startDate,
    required DateTime endDate,
  });
}
