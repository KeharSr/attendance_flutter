import 'package:attendance_flutter/core/common/usecase.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class ResetPasswordParams extends Equatable {
  final String currentPassword;
  final String password;

  const ResetPasswordParams({
    required this.currentPassword,
    required this.password,
  });

  @override
  List<Object?> get props => [currentPassword, password];
}

class ResetPasswordUsecase
    implements UsecaseWithParams<bool, ResetPasswordParams> {
  final IAuthRepository _authRepository;

  ResetPasswordUsecase({required this._authRepository});

  @override
  Future<Either<Failure, bool>> call(ResetPasswordParams params) {
    return _authRepository.resetPassword(
      currentPassword: params.currentPassword,
      password: params.password,
    );
  }
}
