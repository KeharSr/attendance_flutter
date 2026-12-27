import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/features/shifts/data/abstract_shift_data_source.dart';
import 'package:attendance_flutter/features/shifts/data/model/shifts_api_model.dart';

class ShiftsDataSource implements IShiftDataSource {
  final ApiClient _apiClient;

  ShiftsDataSource({required this._apiClient});

  @override
  Future<ShiftsApiModel?> getShiftData({required String userId}) async {
    final response = await _apiClient.get(ApiEndpoints.getMyShifts);
    final data = response.data['data'];
    if (data == null) return null;
    return ShiftsApiModel.fromJson(data as Map<String, dynamic>);
  }
}
