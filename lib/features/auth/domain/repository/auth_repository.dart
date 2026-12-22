import '../entity/biometric_status.dart';

import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/entity/auth_entity.dart';
import 'package:dartz/dartz.dart';

abstract class IAuthRepository {
  Future<Either<Failure, AuthEntity>> createUser(AuthEntity user);
  Future<Either<Failure, AuthEntity>> loginUser({
    required String phone,
    required String password,
  });
  Future<Either<Failure, String>> logoutUser();

  /// The signed-in employee as the server knows them now, role included.
  Future<Either<Failure, AuthEntity>> getCurrentUser();

  Future<Either<Failure, AuthEntity?>> getResumableUser();
  Future<Either<Failure, Unit>> clearExpiredSession();
  Future<Either<Failure, BiometricStatus>> getBiometricStatus();
  Future<Either<Failure, bool>> enableBiometricLogin();
  Future<Either<Failure, BiometricLoginResult>> loginWithBiometrics();
  Future<Either<Failure, bool>> resetPassword({
    required String currentPassword,
    required String password,
  });
  Future<Either<Failure, bool>> uploadProfilePicture({
    required String profileUrl,
  });

  /// The saved photo URL, or null when the user has not uploaded one.
  Future<Either<Failure, String?>> getProfilePicture();

  /// A short-lived private link, or null when nothing has been uploaded.
  Future<Either<Failure, String?>> getCitizenship();

  /// Uploads the image at [filePath] and returns its new private link.
  Future<Either<Failure, String?>> uploadCitizenship({
    required String filePath,
  });

  /// Removes the temporary copy of the photo from the device.
  Future<void> deleteCitizenshipPhoto(String filePath);
}
