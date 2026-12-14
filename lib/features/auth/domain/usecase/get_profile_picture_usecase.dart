import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class GetProfilePictureUsecase implements UsecaseWithOutParams<String?> {
  final IAuthRepository _authRepository;

  GetProfilePictureUsecase({required this._authRepository});

  @override
  Future<Either<Failure, String?>> call() {
    return _authRepository.getProfilePicture();
  }
}

class GetCitizenshipUsecase implements UsecaseWithOutParams<String?> {
  final IAuthRepository _authRepository;

  GetCitizenshipUsecase({required this._authRepository});

  @override
  Future<Either<Failure, String?>> call() {
    return _authRepository.getCitizenship();
  }
}
