import 'package:attendance_flutter/features/auth/domain/entity/auth_entity.dart';
import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  static const _notProvided = Object();
  final bool isLoading;
  final bool isLoggingOut;
  final String? logoutMessage;
  final String? successMessage;
  final String? errorMessage;
  final AuthEntity? user;
  final bool willPasswordShow;
  final bool biometricAvailable, biometricEnabled, isBiometricLoading;
  final bool isUploadingPhoto;

  /// Local path of the photo uploaded during this session.
  final String? profilePhotoPath;

  /// URL of the photo saved on the server.
  final String? profilePhotoUrl;

  final bool isLoadingCitizenship, isUploadingCitizenship;

  /// False until the server has said whether a document exists.
  final bool hasLoadedCitizenship;

  /// Private link that expires after a few minutes, so it must never be saved.
  /// Null when nothing has been uploaded.
  final String? citizenshipUrl;
  final String? citizenshipError;

  /// Temporary photo chosen by the user, not uploaded yet.
  final String? citizenshipPath;

  const AuthState({
    required this.isLoading,
    this.isLoggingOut = false,
    this.biometricAvailable = false,
    this.biometricEnabled = false,
    this.isBiometricLoading = false,
    this.isUploadingPhoto = false,
    this.profilePhotoPath,
    this.profilePhotoUrl,
    this.isLoadingCitizenship = false,
    this.isUploadingCitizenship = false,
    this.hasLoadedCitizenship = false,
    this.citizenshipUrl,
    this.citizenshipError,
    this.citizenshipPath,
    this.logoutMessage,
    required this.successMessage,
    required this.errorMessage,
    required this.user,
    required this.willPasswordShow,
  });

  factory AuthState.initial() => AuthState(
    isLoading: false,
    successMessage: null,
    errorMessage: null,
    user: null,
    willPasswordShow: false,
  );

  AuthState copyWith({
    bool? isLoading,
    bool? isLoggingOut,
    Object? logoutMessage = _notProvided,
    Object? successMessage = _notProvided,
    Object? errorMessage = _notProvided,
    Object? user = _notProvided,
    bool? willPasswordShow,
    bool? biometricAvailable,
    bool? biometricEnabled,
    bool? isBiometricLoading,
    bool? isUploadingPhoto,
    String? profilePhotoPath,
    Object? profilePhotoUrl = _notProvided,
    bool? isLoadingCitizenship,
    bool? isUploadingCitizenship,
    bool? hasLoadedCitizenship,
    Object? citizenshipUrl = _notProvided,
    Object? citizenshipError = _notProvided,
    Object? citizenshipPath = _notProvided,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      isBiometricLoading: isBiometricLoading ?? this.isBiometricLoading,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      profilePhotoUrl: identical(profilePhotoUrl, _notProvided)
          ? this.profilePhotoUrl
          : profilePhotoUrl as String?,
      isLoadingCitizenship: isLoadingCitizenship ?? this.isLoadingCitizenship,
      isUploadingCitizenship:
          isUploadingCitizenship ?? this.isUploadingCitizenship,
      hasLoadedCitizenship: hasLoadedCitizenship ?? this.hasLoadedCitizenship,
      citizenshipUrl: identical(citizenshipUrl, _notProvided)
          ? this.citizenshipUrl
          : citizenshipUrl as String?,
      citizenshipError: identical(citizenshipError, _notProvided)
          ? this.citizenshipError
          : citizenshipError as String?,
      citizenshipPath: identical(citizenshipPath, _notProvided)
          ? this.citizenshipPath
          : citizenshipPath as String?,
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      logoutMessage: identical(logoutMessage, _notProvided)
          ? this.logoutMessage
          : logoutMessage as String?,
      successMessage: identical(successMessage, _notProvided)
          ? this.successMessage
          : successMessage as String?,
      errorMessage: identical(errorMessage, _notProvided)
          ? this.errorMessage
          : errorMessage as String?,
      user: identical(user, _notProvided) ? this.user : user as AuthEntity?,
      willPasswordShow: willPasswordShow ?? this.willPasswordShow,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isLoggingOut,
    logoutMessage,
    successMessage,
    errorMessage,
    user,
    willPasswordShow,
    biometricAvailable,
    biometricEnabled,
    isBiometricLoading,
    isUploadingPhoto,
    profilePhotoPath,
    profilePhotoUrl,
    isLoadingCitizenship,
    isUploadingCitizenship,
    hasLoadedCitizenship,
    citizenshipUrl,
    citizenshipError,
    citizenshipPath,
  ];
}
