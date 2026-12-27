import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/features/dashboard/data/data_source/abstract_attendance_data_source.dart';
import 'package:attendance_flutter/features/dashboard/data/model/attendance_model.dart';

class AttendanceDataSource implements IAttendanceDataSource {
  final ApiClient _apiClient;
  AttendanceDataSource({required this._apiClient});

  @override
  Future<AttendanceModel> clockIn({
    required double latitude,
    required double longitude,
    required num accuracy,
    String? lateReason,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.clockIn,
      data: {
        "lateReason": ?lateReason,
        "location": {
          "latitude": latitude,
          "longitude": longitude,
          "accuracy": accuracy,
        },
      },
    );
    final newResponse = response.data;
    return AttendanceModel.fromJson(
      newResponse["data"] as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceModel> clockOut({
    required double latitude,
    required double longitude,
    required num accuracy,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.clockOut,
      data: {
        "location": {
          "latitude": latitude,
          "longitude": longitude,
          "accuracy": accuracy,
        },
      },
    );
    final newResponse = response.data;
    return AttendanceModel.fromJson(
      newResponse["data"] as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceModel> submitLateReason({required String reason}) async {
    final response = await _apiClient.patch(
      ApiEndpoints.lateReason,
      data: {'lateReason': reason},
    );
    return AttendanceModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceModel?> fetchTodayAttendance() async {
    final response = await _apiClient.get(ApiEndpoints.todayAttendance);
    final data = response.data['data'];
    if (data == null) return null;
    return AttendanceModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<AttendanceModel>> fetchAttendanceHistory({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.attendanceHistory,
      queryParameters: {
        'startDate': DateTimeUtils.dateOnly(startDate),
        'endDate': DateTimeUtils.dateOnly(endDate),
      },
    );
    final data = response.data['data'];
    if (data == null) return [];
    return (data as List)
        .map((item) => AttendanceModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
