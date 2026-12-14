import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/get_profile_picture_usecase.dart';
import 'package:dartz/dartz.dart';

/// An account that has not uploaded its citizenship.
class StubGetCitizenshipUsecase implements GetCitizenshipUsecase {
  @override
  Future<Either<Failure, String?>> call() async => const Right(null);
}
