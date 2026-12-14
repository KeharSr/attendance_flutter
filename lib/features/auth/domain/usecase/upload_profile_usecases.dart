import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class UploadProfilePictureParams extends Equatable {
  final String profileUrl;

  const UploadProfilePictureParams({required this.profileUrl});

  @override
  List<Object?> get props => [profileUrl];
}

class UploadProfilePictureUsecase
    implements UsecaseWithParams<bool, UploadProfilePictureParams> {
  final IAuthRepository _authRepository;

  UploadProfilePictureUsecase({required this._authRepository});

  @override
  Future<Either<Failure, bool>> call(UploadProfilePictureParams params) {
    return _authRepository.uploadProfilePicture(profileUrl: params.profileUrl);
  }
}

class UploadCitizenshipParams extends Equatable {
  final String filePath;

  const UploadCitizenshipParams({required this.filePath});

  @override
  List<Object?> get props => [filePath];
}

class UploadCitizenshipUsecase
    implements UsecaseWithParams<String?, UploadCitizenshipParams> {
  final IAuthRepository _authRepository;

  UploadCitizenshipUsecase({required this._authRepository});

  @override
  Future<Either<Failure, String?>> call(UploadCitizenshipParams params) {
    return _authRepository.uploadCitizenship(filePath: params.filePath);
  }
}

class DeleteCitizenshipPhotoUsecase {
  final IAuthRepository _authRepository;

  DeleteCitizenshipPhotoUsecase({required this._authRepository});

  Future<void> call(String filePath) {
    return _authRepository.deleteCitizenshipPhoto(filePath);
  }
}
