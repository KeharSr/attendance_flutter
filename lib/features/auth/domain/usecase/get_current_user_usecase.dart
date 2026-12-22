import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/entity/auth_entity.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

/// Loads the signed-in employee's profile, role included, from the server.
class GetCurrentUserUsecase implements UsecaseWithOutParams<AuthEntity> {
  final IAuthRepository _authRepository;

  GetCurrentUserUsecase({required this._authRepository});

  @override
  Future<Either<Failure, AuthEntity>> call() {
    return _authRepository.getCurrentUser();
  }
}
