import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/api/api_response.dart';
import 'package:attendance_flutter/features/auth/data/data_source/abstract_auth_data_source.dart';
import 'package:attendance_flutter/features/auth/data/model/auth_api_model.dart';

class AuthDataSource implements IAuthDataSource {
  AuthDataSource({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<ApiResponse<AuthApiModel>> createUser(AuthApiModel model) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.createUser,
      data: model.toJson(),
    );
    final json = response.data;
    if (json == null) {
      throw ApiException(
        message: 'Failure from server',
        statusCode: response.statusCode,
        data: json,
      );
    }

    final data = json['data'];
    return ApiResponse(
      data: AuthApiModel.fromJson(data is Map<String, dynamic> ? data : json),
      message: _message(json),
      statusCode: response.statusCode,
    );
  }

  String _message(Map<String, dynamic> json) {
    final message = json['message'] ?? json['msg'];
    return message is String && message.isNotEmpty
        ? message
        : 'Request completed successfully';
  }

  @override
  Future<AuthApiModel> loginUser({
    required String phone,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.loginUser,
      data: {"phone": phone, "password": password},
    );

    try {
      final user = AuthApiModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
      if (user.id == null || user.id!.trim().isEmpty) {
        throw const FormatException(
          'The sign-in response is missing the employee ID.',
        );
      }
      return user;
    } catch (_) {
      // Do not leave new tokens paired with an old cached employee/enrollment.
      await _apiClient.clearTokens();
      rethrow;
    }
  }

  @override
  Future<String> logoutUser() async {
    // Keep credentials until the authenticated backend session is revoked.
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.logout,
    );
    final json = response.data;
    if (json == null || json['success'] != true) {
      throw ApiException(
        message: json == null
            ? 'Unable to sign out. Please try again.'
            : _message(json),
        statusCode: response.statusCode,
      );
    }
    return _message(json);
  }

  @override
  Future<void> clearSavedSession() => _apiClient.clearTokens();

  @override
  Future<bool> restoreSavedSession() => _apiClient.restoreSavedSession();

  @override
  @override
  Future<bool> resetPassword({
    required String currentPassword,
    required String password,
  }) async {
    final response = await _apiClient.patch(
      ApiEndpoints.resetPassword,
      data: {"currentPassword": currentPassword, "password": password},
    );

    final data = response.data;

    return data['success'] == true;
  }
}
