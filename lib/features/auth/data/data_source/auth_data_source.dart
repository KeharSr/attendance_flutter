import 'dart:io';
import 'dart:typed_data';

import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/api/api_response.dart';
import 'package:attendance_flutter/features/auth/data/data_source/abstract_auth_data_source.dart';
import 'package:attendance_flutter/features/auth/data/model/auth_api_model.dart';
import 'package:dio/dio.dart';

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
  Future<AuthApiModel> getCurrentUser() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.me,
    );
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(
        message: 'Invalid profile response.',
        statusCode: response.statusCode,
      );
    }
    final user = AuthApiModel.fromJson(data);
    if (user.id == null || user.id!.trim().isEmpty) {
      throw ApiException(
        message: 'The profile response is missing the employee ID.',
        statusCode: response.statusCode,
      );
    }
    return user;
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

  @override
  Future<bool> uploadProfilePicture({required String profileUrl}) async {
    final response = await _apiClient.postMultipart<Map<String, dynamic>>(
      ApiEndpoints.profilePicture,
      fields: {'profilePicture': await MultipartFile.fromFile(profileUrl)},
    );

    return response.data?['success'] == true;
  }

  @override
  Future<String?> getProfilePicture() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.profilePicture,
    );

    final data = response.data?['data'];
    final url = data is Map ? data['profile_url'] : null;
    return url is String && url.isNotEmpty ? url : null;
  }

  static const _maxCitizenshipBytes = 5 * 1024 * 1024;

  @override
  Future<String?> getCitizenship() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.citizenship,
    );
    return _citizenshipUrl(response.data);
  }

  @override
  Future<String?> uploadCitizenship({required String filePath}) async {
    final bytes = await File(filePath).readAsBytes();
    final type = _imageType(bytes);
    if (type == null) {
      throw const ApiException(message: 'Choose a JPG, PNG or WEBP image.');
    }
    if (bytes.length > _maxCitizenshipBytes) {
      throw const ApiException(message: 'The image is too large (max 5 MB).');
    }
    final response = await _apiClient.postMultipart<Map<String, dynamic>>(
      ApiEndpoints.citizenship,
      fields: {
        // The server rejects application/octet-stream, so the type is explicit.
        'citizenship': MultipartFile.fromBytes(
          bytes,
          filename: 'citizenship.${type == 'jpeg' ? 'jpg' : type}',
          contentType: DioMediaType('image', type),
        ),
      },
    );
    return _citizenshipUrl(response.data);
  }

  @override
  Future<void> deleteCitizenshipPhoto(String filePath) async {
    final file = File(filePath);
    final name = file.uri.pathSegments.last;
    try {
      if (await file.exists()) await file.delete();
      // On Android, image_picker compresses a gallery photo to
      // <cache>/scaled_<name> and leaves the original in <cache>/<uuid>/<name>.
      const prefix = 'scaled_';
      if (!name.startsWith(prefix)) return;
      await for (final entry in file.parent.list()) {
        if (entry is! Directory) continue;
        final original = File('${entry.path}/${name.substring(prefix.length)}');
        if (await original.exists()) await original.delete();
      }
    } on FileSystemException {
      // The system may clear the cache first; nothing is left to delete.
    }
  }

  String? _citizenshipUrl(Map<String, dynamic>? json) {
    final data = json?['data'];
    if (data is! Map) {
      throw const FormatException('Invalid citizenship response.');
    }
    return data['citizenship_url'] as String?;
  }

  /// Read from the content, because a compressed photo can keep the file
  /// extension of its original format.
  String? _imageType(Uint8List bytes) {
    bool has(int offset, List<int> signature) =>
        bytes.length >= offset + signature.length &&
        signature.indexed.every((e) => bytes[offset + e.$1] == e.$2);
    if (has(0, const [0xFF, 0xD8, 0xFF])) return 'jpeg';
    if (has(0, const [0x89, 0x50, 0x4E, 0x47])) return 'png';
    if (has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits)) return 'webp';
    return null;
  }
}
