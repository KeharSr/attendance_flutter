import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/features/holiday/data/data_source/abstract_holiday_data_source.dart';
import 'package:attendance_flutter/features/holiday/data/model/holiday_model.dart';

class HolidayDataSource implements IHolidayDataSource {
  const HolidayDataSource({required this._apiClient});
  final ApiClient _apiClient;

  @override
  Future<List<HolidayModel>> getHolidays({
    required String organizationId,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.holidays(organizationId),
    );
    final json = response.data;
    if (json == null || json['success'] != true) {
      throw ApiException(
        message: json?['message'] is String
            ? json!['message'] as String
            : 'Unable to load holidays. Please try again.',
        statusCode: response.statusCode,
      );
    }
    final data = json['data'];
    if (data is! List) {
      throw const FormatException('Invalid holiday response.');
    }
    return data
        .map((item) => HolidayModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
