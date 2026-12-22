import 'dart:async';

import 'package:attendance_flutter/features/auth/domain/usecase/reset_password_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/upload_profile_usecases.dart';
import 'package:attendance_flutter/features/notifications/presentation/providers/notification_providers.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/view_model/dashboard_navigation.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/auth/domain/entity/auth_entity.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/create_user_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/login_user_usecase.dart';
import 'package:attendance_flutter/features/auth/presentation/view_model/state/auth_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class AuthViewModel extends Notifier<AuthState> {
  AuthViewModel();
  int _biometricOperation = 0;
  int _statusRequest = 0;
  int _photoRequest = 0;
  int _profileRequest = 0;
  int _citizenshipSession = 0;
  bool _isCitizenshipOpen = false;
  bool _isPickingCitizenship = false;

  @override
  AuthState build() {
    return AuthState.initial();
  }

  Future<void> createUser(AuthEntity entity) async {
    state = state.copyWith(
      isLoading: true,
      successMessage: null,
      errorMessage: null,
    );

    final createUserUseCase = ref.read(createUserUseCaseProvider);
    final result = await createUserUseCase.call(
      CreateUserParams(
        name: entity.name,
        phone: entity.phone,
        password: entity.password,
      ),
    );
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          successMessage: null,
          errorMessage: failure.message,
          user: null,
        );
      },
      (user) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: null,
          successMessage: 'User created successfully',
          user: user,
        );
      },
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(willPasswordShow: !state.willPasswordShow);
  }

  Future<void> loginUser({
    required String phone,
    required String password,
  }) async {
    if (state.isLoading || state.isLoggingOut || state.isBiometricLoading) {
      return;
    }
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
      logoutMessage: null,
    );
    _biometricOperation++;
    _statusRequest++;
    // A profile still loading for the previous session must not land here.
    _profileRequest++;
    final result = await ref
        .read(loginUserUseCaseProvider)
        .call(LoginParams(phone: phone, password: password));
    if (!ref.mounted) return;
    await result.fold<Future<void>>(
      (failure) async {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (user) async {
        if (!ref.mounted) return;
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Login successful',
          user: user,
        );
        ref.read(authSessionProvider.notifier).markLoggedIn();
        unawaited(loadBiometricStatus());
      },
    );
  }

  /// Keeps the employee signed in after a restart. A session the server no
  /// longer accepts still returns to sign-in through [expireSession].
  Future<void> restoreSession() async {
    final operation = ++_biometricOperation;
    final result = await ref.read(getResumableUserUsecaseProvider).call();
    // A sign-in or expiry that happened meanwhile takes precedence.
    if (!ref.mounted ||
        operation != _biometricOperation ||
        ref.read(authSessionProvider)) {
      return;
    }
    final user = result.fold((_) => null, (user) => user);
    if (user == null) return;
    // The saved session only proves who is signed in; it has no role. The
    // profile comes from the server, without holding up the splash.
    state = state.copyWith(user: user);
    ref.read(authSessionProvider.notifier).markLoggedIn();
    unawaited(loadCurrentUser());
  }

  /// Replaces the user with the server's profile (role, name, organization).
  /// Returns null if it could not be loaded or the session changed meanwhile.
  Future<AuthEntity?> loadCurrentUser() async {
    final request = ++_profileRequest;
    final result = await ref.read(getCurrentUserUsecaseProvider).call();
    if (!ref.mounted ||
        request != _profileRequest ||
        !ref.read(authSessionProvider)) {
      return null;
    }
    return result.fold((_) => null, (user) {
      state = state.copyWith(user: user);
      return user;
    });
  }

  Future<void> logoutUser() => _logout();

  Future<void> _logout({bool disableBiometrics = false}) async {
    if (!ref.read(authSessionProvider) ||
        state.isLoading ||
        state.isLoggingOut ||
        state.isBiometricLoading) {
      return;
    }
    state = state.copyWith(
      isLoggingOut: true,
      errorMessage: null,
      successMessage: null,
      logoutMessage: null,
    );
    _biometricOperation++;
    _statusRequest++;
    final notifications = ref.read(notificationViewModelProvider.notifier);
    final detached = await notifications.prepareLogout();
    if (!ref.mounted || !ref.read(authSessionProvider)) return;
    final detachFailure = detached.fold((failure) => failure, (_) => null);
    if (detachFailure != null) {
      state = state.copyWith(
        isLoggingOut: false,
        errorMessage: detachFailure.message,
      );
      unawaited(notifications.activate(requestPermission: false));
      return;
    }
    final result = disableBiometrics
        ? await ref.read(disableBiometricAndLogoutUsecaseProvider).call()
        : await ref.read(logoutUserUsecaseProvider).call();
    if (!ref.mounted || !ref.read(authSessionProvider)) return;
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoggingOut: false,
          errorMessage: failure.message,
        );
        unawaited(notifications.activate(requestPermission: false));
      },
      (message) {
        _completeLogout(message);
      },
    );
  }

  Future<void> expireSession() async {
    _biometricOperation++;
    _statusRequest++;
    await ref.read(clearExpiredSessionUsecaseProvider).call();
    if (!ref.mounted) return;
    _completeLogout('Your session has expired. Please sign in again.');
  }

  Future<void> loadBiometricStatus() async {
    final request = ++_statusRequest;
    final result = await ref.read(getBiometricStatusUsecaseProvider).call();
    if (!ref.mounted ||
        request != _statusRequest ||
        state.isBiometricLoading ||
        state.isLoggingOut) {
      return;
    }
    result.fold(
      (_) {},
      (status) => state = state.copyWith(
        biometricAvailable: status.available,
        biometricEnabled: status.enabled,
      ),
    );
  }

  Future<void> setBiometricLoginEnabled(bool enabled) async {
    if (state.isLoading ||
        state.isLoggingOut ||
        state.isBiometricLoading ||
        !ref.read(authSessionProvider)) {
      return;
    }
    if (!enabled) {
      await _logout(disableBiometrics: true);
      return;
    }
    final operation = ++_biometricOperation;
    _statusRequest++;
    state = state.copyWith(
      isBiometricLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    final result = await ref.read(enableBiometricLoginUsecaseProvider).call();
    if (!ref.mounted || operation != _biometricOperation) return;
    result.fold(
      (failure) => state = state.copyWith(
        isBiometricLoading: false,
        errorMessage: failure.message,
      ),
      (enabled) => state = state.copyWith(
        isBiometricLoading: false,
        biometricEnabled: enabled || state.biometricEnabled,
        biometricAvailable: enabled || state.biometricAvailable,
        successMessage: enabled ? 'Biometric sign-in enabled.' : null,
      ),
    );
  }

  Future<void> loginWithBiometrics() async {
    if (state.isLoading || state.isLoggingOut || state.isBiometricLoading) {
      return;
    }
    final operation = ++_biometricOperation;
    _statusRequest++;
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
      logoutMessage: null,
    );
    final result = await ref.read(loginWithBiometricsUsecaseProvider).call();
    if (!ref.mounted || operation != _biometricOperation) return;
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (result) {
        final user = result.user;
        if (user == null) {
          state = state.copyWith(isLoading: false);
          return;
        }
        state = state.copyWith(
          isLoading: false,
          user: user,
          successMessage: 'Login successful',
        );
        ref.read(authSessionProvider.notifier).markLoggedIn();
        unawaited(loadCurrentUser());
      },
    );
  }

  /// Returns null on success, or the error to show in the password form.
  Future<String?> resetUserPassword({
    required String currentPassword,
    required String password,
  }) async {
    state = state.copyWith(
      isLoading: true,
      successMessage: null,
      errorMessage: null,
    );

    final resetPasswordUsecase = ref.read(resetPasswordUserUseCaseProvider);
    final result = await resetPasswordUsecase.call(
      ResetPasswordParams(currentPassword: currentPassword, password: password),
    );
    if (ref.mounted) state = state.copyWith(isLoading: false);
    return result.fold((failure) => failure.message, (_) => null);
  }

  Future<void> loadProfilePicture() async {
    final request = ++_photoRequest;
    final result = await ref.read(getProfilePictureUsecaseProvider).call();
    if (!ref.mounted || request != _photoRequest) return;
    result.fold(
      (_) {},
      (url) => state = state.copyWith(profilePhotoUrl: url),
    );
  }

  Future<void> pickProfilePicture(ImageSource source) async {
    if (state.isUploadingPhoto || state.isLoggingOut) return;
    state = state.copyWith(successMessage: null, errorMessage: null);
    final XFile? file;
    try {
      file = await ref
          .read(imagePickerProvider)
          .pickImage(
            source: source,
            maxWidth: 800,
            maxHeight: 800,
            imageQuality: 80,
          );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        errorMessage: 'Could not access the photo. Check permissions.',
      );
      return;
    }
    if (file == null || !ref.mounted || !ref.read(authSessionProvider)) return;
    await uploadProfilePicture(file.path);
  }

  Future<void> uploadProfilePicture(String filePath) async {
    if (state.isUploadingPhoto || state.isLoggingOut) return;
    state = state.copyWith(
      isUploadingPhoto: true,
      successMessage: null,
      errorMessage: null,
    );

    final result = await ref
        .read(uploadProfilePictureUsecaseProvider)
        .call(UploadProfilePictureParams(profileUrl: filePath));
    if (!ref.mounted || !state.isUploadingPhoto) return;
    result.fold(
      (failure) {
        state = state.copyWith(
          isUploadingPhoto: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(
          isUploadingPhoto: false,
          profilePhotoPath: filePath,
          successMessage: 'Profile photo updated.',
        );
      },
    );
  }

  Future<void> openCitizenship() {
    _isCitizenshipOpen = true;
    return loadCitizenship();
  }

  /// Forgets the private link and deletes the chosen photo once the user
  /// leaves. An upload in progress is allowed to finish first.
  void closeCitizenship() {
    if (!ref.mounted) return;
    _isCitizenshipOpen = false;
    if (!state.isUploadingCitizenship) _clearCitizenship();
  }

  void _clearCitizenship() {
    _citizenshipSession++;
    _deleteCitizenshipPhoto(state.citizenshipPath);
    state = state.copyWith(
      isLoadingCitizenship: false,
      hasLoadedCitizenship: false,
      citizenshipUrl: null,
      citizenshipError: null,
      citizenshipPath: null,
    );
  }

  void _deleteCitizenshipPhoto(String? path) {
    if (path == null) return;
    unawaited(ref.read(deleteCitizenshipPhotoUsecaseProvider).call(path));
  }

  /// Always asks for a new link, because each one expires.
  Future<void> loadCitizenship() async {
    if (state.isLoadingCitizenship || state.isUploadingCitizenship) return;
    final session = _citizenshipSession;
    state = state.copyWith(isLoadingCitizenship: true, citizenshipError: null);
    final result = await ref.read(getCitizenshipUsecaseProvider).call();
    if (!ref.mounted || session != _citizenshipSession) return;
    state = result.fold(
      (failure) => state.copyWith(
        isLoadingCitizenship: false,
        citizenshipError: failure.message,
      ),
      (url) => state.copyWith(
        isLoadingCitizenship: false,
        hasLoadedCitizenship: true,
        citizenshipUrl: url,
      ),
    );
  }

  Future<void> pickCitizenshipPhoto(ImageSource source) async {
    if (_isPickingCitizenship || state.isUploadingCitizenship) return;
    _isPickingCitizenship = true;
    state = state.copyWith(successMessage: null, errorMessage: null);
    try {
      final file = await ref
          .read(imagePickerProvider)
          .pickImage(
            source: source,
            maxWidth: 2400,
            maxHeight: 2400,
            imageQuality: 85,
          );
      if (file == null || !ref.mounted) return;
      if (!_isCitizenshipOpen) {
        _deleteCitizenshipPhoto(file.path);
        return;
      }
      final previous = state.citizenshipPath;
      state = state.copyWith(citizenshipPath: file.path);
      if (previous != file.path) _deleteCitizenshipPhoto(previous);
    } catch (error) {
      if (!ref.mounted || !_isCitizenshipOpen) return;
      final name = source == ImageSource.camera ? 'camera' : 'gallery';
      final denied =
          error is PlatformException && error.code.contains('access');
      state = state.copyWith(
        errorMessage: denied
            ? 'Allow $name access in your device settings, then try again.'
            : 'Could not open the $name. Please try again.',
      );
    } finally {
      _isPickingCitizenship = false;
    }
  }

  Future<void> uploadCitizenship() async {
    final path = state.citizenshipPath;
    if (path == null || state.isUploadingCitizenship || state.isLoggingOut) {
      return;
    }
    // Also drops a load still in progress; the upload returns a newer link.
    final session = ++_citizenshipSession;
    state = state.copyWith(
      isLoadingCitizenship: false,
      isUploadingCitizenship: true,
      successMessage: null,
      errorMessage: null,
    );
    final result = await ref
        .read(uploadCitizenshipUsecaseProvider)
        .call(UploadCitizenshipParams(filePath: path));
    if (!ref.mounted || session != _citizenshipSession) return;
    result.fold(
      (failure) => state = state.copyWith(
        isUploadingCitizenship: false,
        errorMessage: failure.message,
      ),
      (url) {
        _deleteCitizenshipPhoto(path);
        state = state.copyWith(
          isUploadingCitizenship: false,
          hasLoadedCitizenship: true,
          citizenshipUrl: url,
          citizenshipError: null,
          citizenshipPath: null,
          successMessage: 'Citizenship uploaded.',
        );
      },
    );
    if (!_isCitizenshipOpen) {
      _clearCitizenship();
    } else if (!state.hasLoadedCitizenship && state.citizenshipError == null) {
      unawaited(loadCitizenship());
    }
  }

  void _completeLogout(String message) {
    _photoRequest++;
    _profileRequest++;
    _citizenshipSession++;
    _deleteCitizenshipPhoto(state.citizenshipPath);
    state = AuthState.initial().copyWith(logoutMessage: message);
    ref.read(authSessionProvider.notifier).markLoggedOut();
    ref.invalidate(attendanceViewModelProvider);
    ref.invalidate(leaveViewModelProvider);
    ref.invalidate(overtimeViewModelProvider);
    ref.invalidate(missingAttendanceViewModelProvider);
    ref.invalidate(holidayViewModelProvider);
    ref.invalidate(dashboardNavigationProvider);
  }
}
