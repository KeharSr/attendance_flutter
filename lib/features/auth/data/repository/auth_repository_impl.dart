import 'package:attendance_flutter/core/service/token_storage/token_local_data_source.dart';

import '../data_source/biometric_local_data_source.dart';
import '../data_source/auth_session_local_data_source.dart';
import '../../domain/entity/biometric_status.dart';

import 'package:dio/dio.dart';
import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/data/data_source/abstract_auth_data_source.dart';
import 'package:attendance_flutter/features/auth/data/model/auth_api_model.dart';
import 'package:attendance_flutter/features/auth/domain/entity/auth_entity.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final IAuthDataSource _authDataSource;

  const AuthRepositoryImpl({
    required this._authDataSource,
    required this._biometrics,
    required this._tokenStore,
    required this._session,
  });

  final BiometricLocalDataSource _biometrics;
  final TokenLocalDataSource _tokenStore;
  final AuthSessionLocalDataSource _session;

  @override
  Future<Either<Failure, AuthEntity>> createUser(AuthEntity user) async {
    try {
      final model = AuthApiModel.fromEntity(user);

      final result = await _authDataSource.createUser(model);

      return Right(result.data.toEntity());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> loginUser({
    required String phone,
    required String password,
  }) async {
    try {
      final result = await _authDataSource.loginUser(
        phone: phone,
        password: password,
      );
      final user = result.toEntity();
      // A password login to a different account must never inherit enrollment.
      if (!await _tokenStore.isBiometricEnabledFor(user.id ?? '')) {
        await _tokenStore.disableBiometrics();
      }
      await _session.saveUser(user);
      return Right(user);
    } catch (e) {
      return Left((ServerFailure(message: e.toString())));
    }
  }

  @override
  Future<Either<Failure, String>> logoutUser() async {
    try {
      final message = await _authDataSource.logoutUser();
      await _authDataSource.clearSavedSession();
      await _session.clear();
      return Right(message);
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to sign out. Please try again.'),
      );
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> getCurrentUser() async {
    try {
      final user = (await _authDataSource.getCurrentUser()).toEntity();
      // Keep the saved session in step with the server (name, phone, org).
      await _session.saveUser(user);
      return Right(user);
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (_) {
      return const Left(
        ServerFailure(
          message: 'Unable to load your profile. Check your connection and try again.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, AuthEntity?>> getResumableUser() async {
    try {
      final user = _session.getSavedUser();
      if (user == null) return const Right(null);
      final refresh = await _tokenStore.getRefreshToken();
      if (refresh == null || refresh.isEmpty) return const Right(null);
      // Employees who enabled biometrics unlock the app on every fresh start.
      if (await _tokenStore.isBiometricEnabledFor(user.id ?? '')) {
        return const Right(null);
      }
      return Right(user);
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to read the saved session.'),
      );
    }
  }

  @override
  Future<Either<Failure, BiometricStatus>> getBiometricStatus() async {
    try {
      final userId = _session.getSavedUser()?.id;
      final available = await _biometrics.isAvailable();
      final enabled =
          userId != null && await _tokenStore.isBiometricEnabledFor(userId);
      return Right(BiometricStatus(available: available, enabled: enabled));
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to read biometric settings.'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> enableBiometricLogin() async {
    try {
      final userId = _session.getSavedUser()?.id;
      final refresh = await _tokenStore.getRefreshToken();
      if (userId == null ||
          userId.isEmpty ||
          refresh == null ||
          refresh.isEmpty) {
        return const Left(
          ServerFailure(message: 'Sign in before enabling biometric sign-in.'),
        );
      }
      if (!await _biometrics.isAvailable()) {
        return const Left(
          ServerFailure(
            message:
                'Set up fingerprint or Face ID in your device settings first.',
          ),
        );
      }
      if (!await _biometrics.authenticate(
        reason: 'Verify your identity to enable biometric sign-in.',
      )) {
        return const Right(false);
      }
      if (_session.getSavedUser()?.id != userId) {
        return const Left(
          ServerFailure(message: 'Your account changed. Please sign in again.'),
        );
      }
      await _tokenStore.enableBiometricsFor(userId);
      return const Right(true);
    } on BiometricDeviceException catch (error) {
      return Left(ServerFailure(message: error.message));
    } catch (_) {
      return const Left(
        ServerFailure(
          message: 'Unable to enable biometric sign-in. Please try again.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BiometricLoginResult>> loginWithBiometrics() async {
    try {
      final user = _session.getSavedUser();
      final userId = user?.id;
      if (user == null ||
          userId == null ||
          !await _tokenStore.isBiometricEnabledFor(userId)) {
        return const Left(
          ServerFailure(
            message: 'Sign in with your password and enable biometric sign-in in Profile.',
          ),
        );
      }
      if (!await _biometrics.isAvailable()) {
        return const Left(
          ServerFailure(
            message:
                'Biometrics are unavailable. Use your password to sign in.',
          ),
        );
      }
      if (!await _biometrics.authenticate(
        reason: 'Verify your identity to sign in to GBN Store.',
      )) {
        return const Right(BiometricLoginResult.cancelled());
      }
      // Recheck enrollment after the OS prompt, in case the session was cleared.
      if (_session.getSavedUser()?.id != userId ||
          !await _tokenStore.isBiometricEnabledFor(userId)) {
        return const Left(
          ServerFailure(message: 'Your session changed. Please sign in again.'),
        );
      }
      if (!await _authDataSource.restoreSavedSession()) {
        return const Left(
          ServerFailure(
            message: 'Your session expired. Sign in with your password.',
            statusCode: 401,
          ),
        );
      }
      return Right(BiometricLoginResult.authenticated(user));
    } on BiometricDeviceException catch (error) {
      return Left(ServerFailure(message: error.message));
    } on DioException catch (error) {
      // Preserve enrollment and tokens on transient errors and server outages.
      return Left(
        ServerFailure(
          message: 'Unable to verify your session. Check your connection and try again.',
          statusCode: error.response?.statusCode,
        ),
      );
    } catch (_) {
      return const Left(
        ServerFailure(
          message: 'Unable to sign in with biometrics. Try again or use your password.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> clearExpiredSession() async {
    try {
      await _session.clear();
      return const Right(unit);
    } catch (_) {
      return const Left(
        ServerFailure(message: 'Unable to clear the saved profile.'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> resetPassword({
    required String currentPassword,
    required String password,
  }) async {
    try {
      final response = await _authDataSource.resetPassword(
        currentPassword: currentPassword,
        password: password,
      );

      if (response) {
        return const Right(true);
      }

      return Left(ServerFailure(message: 'Failed to reset password'));
    } on ApiException catch (error) {
      return Left(
        ServerFailure(message: error.message, statusCode: error.statusCode),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> uploadProfilePicture({
    required String profileUrl,
  }) async {
    try {
      final response = await _authDataSource.uploadProfilePicture(
        profileUrl: profileUrl,
      );

      if (response) {
        return const Right(true);
      }
      return Left(ServerFailure(message: 'Failed upload profile picture'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getProfilePicture() async {
    try {
      return Right(await _authDataSource.getProfilePicture());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getCitizenship() => _citizenshipRequest(
    _authDataSource.getCitizenship,
    fallback: 'Unable to load your citizenship. Please try again.',
  );

  @override
  Future<Either<Failure, String?>> uploadCitizenship({
    required String filePath,
  }) => _citizenshipRequest(
    () => _authDataSource.uploadCitizenship(filePath: filePath),
    fallback: 'Unable to upload your citizenship. Please try again.',
  );

  @override
  Future<void> deleteCitizenshipPhoto(String filePath) =>
      _authDataSource.deleteCitizenshipPhoto(filePath);

  /// Shows the server's message, or plain wording when there is none.
  Future<Either<Failure, String?>> _citizenshipRequest(
    Future<String?> Function() request, {
    required String fallback,
  }) async {
    try {
      return Right(await request());
    } on ApiException catch (error) {
      final data = error.data;
      final hasMessage =
          error.type == null || data is Map && data['message'] is String;
      final message = hasMessage
          ? error.message
          : error.statusCode == 413
          ? 'The image is too large (max 5 MB).'
          : error.statusCode == null
          ? 'Check your connection and try again.'
          : fallback;
      return Left(
        ServerFailure(message: message, statusCode: error.statusCode),
      );
    } catch (_) {
      return Left(ServerFailure(message: fallback));
    }
  }
}
