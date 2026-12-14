import 'package:attendance_flutter/core/api/api_response.dart';
import 'package:attendance_flutter/features/auth/data/model/auth_api_model.dart';

abstract class IAuthDataSource {
  Future<ApiResponse<AuthApiModel>> createUser(AuthApiModel model);
  Future<AuthApiModel> loginUser({
    required String phone,
    required String password,
  });
  Future<String> logoutUser();
  Future<bool> restoreSavedSession();
  Future<void> clearSavedSession();
  Future<bool> resetPassword({
    required String currentPassword,
    required String password,
  });
  Future<bool> uploadProfilePicture({required String profileUrl});
  Future<String?> getProfilePicture();
  Future<String?> getCitizenship();
  Future<String?> uploadCitizenship({required String filePath});
  Future<void> deleteCitizenshipPhoto(String filePath);
}
