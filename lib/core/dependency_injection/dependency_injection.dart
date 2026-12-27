import 'package:attendance_flutter/core/service/token_storage/token_local_data_source.dart';
import 'package:attendance_flutter/core/service/token_storage/secure_token_local_data_source.dart';
import 'package:attendance_flutter/features/auth/data/data_source/biometric_local_data_source.dart';
import 'package:attendance_flutter/features/auth/data/data_source/auth_session_local_data_source.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/biometric_usecases.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/get_profile_picture_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/logout_user_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/reset_password_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/upload_profile_usecases.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/usecase/delete_missing_attendance_usecase.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/usecase/edit_missing_attendance_usecase.dart';
import 'package:attendance_flutter/features/leave/domain/usecase/delete_leave_usecase.dart';
import 'package:attendance_flutter/features/leave/domain/usecase/edit_leave_usecase.dart';
import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/service/shared_prefs/app_shared_prefs.dart';
import 'package:attendance_flutter/features/auth/data/data_source/auth_data_source.dart';
import 'package:attendance_flutter/features/auth/data/repository/auth_repository_impl.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/create_user_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/login_user_usecase.dart';
import 'package:attendance_flutter/features/auth/presentation/view_model/state/auth_state.dart';
import 'package:attendance_flutter/features/auth/presentation/view_model/view_model/auth_view_model.dart';
import 'package:attendance_flutter/features/dashboard/data/data_source/attendance_data_source.dart';
import 'package:attendance_flutter/features/dashboard/data/repository/attendance_repository_impl.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/clockin_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/clockout_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/submit_late_reason_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/today_attendance_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/attendance_history_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/state/attendance_state.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/view_model/attendance_view_model.dart';
import 'package:attendance_flutter/features/leave/data/data_source/leave_data_source.dart';
import 'package:attendance_flutter/features/leave/data/repository/leave_repository_impl.dart';
import 'package:attendance_flutter/features/leave/domain/usecase/get_all_leave_usecase.dart';
import 'package:attendance_flutter/features/leave/domain/usecase/submit_leave_usecase.dart';
import 'package:attendance_flutter/features/leave/presentation/view_model/state/leave_state.dart';
import 'package:attendance_flutter/features/leave/presentation/view_model/view_model/leave_view_model.dart';
import 'package:attendance_flutter/features/missing_attendance/data/data_source/missing_attendance_data_source.dart';
import 'package:attendance_flutter/features/missing_attendance/data/repository/missing_attendance_repository_impl.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/usecase/create_missing_attendance_usecase.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/usecase/fetch_missing_attendance_usecase.dart';
import 'package:attendance_flutter/features/missing_attendance/presentation/view_model/state/missing_attendance_state.dart';
import 'package:attendance_flutter/features/missing_attendance/presentation/view_model/view_model/missing_attendance_view_model.dart';
import 'package:attendance_flutter/features/overtime/data/data_source/overtime_data_source.dart';
import 'package:attendance_flutter/features/overtime/data/repository/overtime_repository_impl.dart';
import 'package:attendance_flutter/features/overtime/domain/usecase/delete_overtime_usecase.dart';
import 'package:attendance_flutter/features/overtime/domain/usecase/edit_overtime_usecase.dart';
import 'package:attendance_flutter/features/overtime/domain/usecase/get_all_overtime_request_usecase.dart';
import 'package:attendance_flutter/features/overtime/domain/usecase/overtime_request_usecase.dart';
import 'package:attendance_flutter/features/overtime/presentation/view_model/state/overtime_state.dart';
import 'package:attendance_flutter/features/overtime/presentation/view_model/view_model/overtime_view_model.dart';
import 'package:dio/dio.dart';
import 'package:attendance_flutter/features/holiday/data/data_source/holiday_data_source.dart';
import 'package:attendance_flutter/features/holiday/data/repository/holiday_repository_impl.dart';
import 'package:attendance_flutter/features/holiday/domain/repository/holiday_repository.dart';
import 'package:attendance_flutter/features/holiday/domain/usecase/get_holidays_usecase.dart';
import 'package:attendance_flutter/features/holiday/presentation/view_model/state/holiday_state.dart';
import 'package:attendance_flutter/features/holiday/presentation/view_model/view_model/holiday_view_model.dart';
import 'package:attendance_flutter/features/shifts/data/data_source/shifts_data_source.dart';
import 'package:attendance_flutter/features/shifts/data/repository/shifts_repository_impl.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:attendance_flutter/features/shifts/presentation/state/shifts_state.dart';
import 'package:attendance_flutter/features/shifts/presentation/view_model/shifts_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

final dioProvider = Provider((ref) {
  return Dio();
});

final localAuthProvider = Provider((ref) {
  return LocalAuthentication();
});

final imagePickerProvider = Provider((ref) {
  return ImagePicker();
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError(
    'SharedPreferences has not been initialized. '
    'Initialize it in main() and override sharedPreferencesProvider.',
  );
});

final appSharedPrefsProvider = Provider<AppSharedPrefs>((ref) {
  return AppSharedPrefs(sharedPreferences: ref.read(sharedPreferencesProvider));
});

class AuthSessionNotifier extends Notifier<bool> {
  @override
  // Starts locked; AuthViewModel.restoreSession unlocks it during the splash.
  bool build() => false;

  void markLoggedIn() {
    state = true;
  }

  void markLoggedOut() {
    state = false;
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, bool>(
  AuthSessionNotifier.new,
);

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    tokenStore: ref.read(tokenLocalDataSourceProvider),
    onSessionExpired: () async {
      if (!ref.mounted) return;
      await ref.read(authViewModelProvider.notifier).expireSession();
    },
  );
});

final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  return AuthDataSource(apiClient: ref.read(apiClientProvider));
});

final authRepositoryImplProvider = Provider<AuthRepositoryImpl>((ref) {
  return AuthRepositoryImpl(
    authDataSource: ref.read(authDataSourceProvider),
    biometrics: ref.read(biometricLocalDataSourceProvider),
    tokenStore: ref.read(tokenLocalDataSourceProvider),
    session: ref.read(authSessionLocalDataSourceProvider),
  );
});

final createUserUseCaseProvider = Provider<CreateUserUsecase>((ref) {
  return CreateUserUsecase(
    authRepository: ref.read(authRepositoryImplProvider),
  );
});
final loginUserUseCaseProvider = Provider<LoginUserUsecase>((ref) {
  return LoginUserUsecase(
    iAuthRepository: ref.read(authRepositoryImplProvider),
  );
});

final resetPasswordUserUseCaseProvider = Provider<ResetPasswordUsecase>((ref) {
  return ResetPasswordUsecase(
    authRepository: ref.read(authRepositoryImplProvider),
  );
});

final uploadProfilePictureUsecaseProvider =
    Provider<UploadProfilePictureUsecase>((ref) {
      return UploadProfilePictureUsecase(
        authRepository: ref.read(authRepositoryImplProvider),
      );
    });

final getProfilePictureUsecaseProvider = Provider<GetProfilePictureUsecase>((
  ref,
) {
  return GetProfilePictureUsecase(
    authRepository: ref.read(authRepositoryImplProvider),
  );
});

final getCitizenshipUsecaseProvider = Provider<GetCitizenshipUsecase>((ref) {
  return GetCitizenshipUsecase(
    authRepository: ref.read(authRepositoryImplProvider),
  );
});

final uploadCitizenshipUsecaseProvider = Provider<UploadCitizenshipUsecase>((
  ref,
) {
  return UploadCitizenshipUsecase(
    authRepository: ref.read(authRepositoryImplProvider),
  );
});

final deleteCitizenshipPhotoUsecaseProvider =
    Provider<DeleteCitizenshipPhotoUsecase>((ref) {
      return DeleteCitizenshipPhotoUsecase(
        authRepository: ref.read(authRepositoryImplProvider),
      );
    });

final getResumableUserUsecaseProvider = Provider(
  (ref) => GetResumableUserUsecase(ref.read(authRepositoryImplProvider)),
);

final logoutUserUsecaseProvider = Provider(
  (ref) =>
      LogoutUserUsecase(authRepository: ref.read(authRepositoryImplProvider)),
);

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(() {
  return AuthViewModel();
});

// ================================ Attendance Provider ===================================

final attendanceDataSourceProvider = Provider(
  (ref) => AttendanceDataSource(apiClient: ref.read(apiClientProvider)),
);

final attendanceRepositoyImplProvider = Provider((ref) {
  return AttendanceRepositoryImpl(
    attendanceDataSource: ref.read(attendanceDataSourceProvider),
  );
});

final clockInUseCaseProvider = Provider(
  (ref) => ClockinUsecase(
    iAttendanceRepository: ref.read(attendanceRepositoyImplProvider),
  ),
);

final clockOutUseCaseProvider = Provider(
  (ref) => ClockOutUseCase(
    iAttendanceRepository: ref.read(attendanceRepositoyImplProvider),
  ),
);

final todayAttendanceUsecaseProvider = Provider(
  (ref) => TodayAttendanceUsecase(
    iAttendanceRepository: ref.read(attendanceRepositoyImplProvider),
  ),
);

final submitLateReasonUsecaseProvider = Provider(
  (ref) => SubmitLateReasonUsecase(
    iAttendanceRepository: ref.read(attendanceRepositoyImplProvider),
  ),
);

final attendanceHistoryUsecaseProvider = Provider(
  (ref) => AttendanceHistoryUsecase(
    repository: ref.read(attendanceRepositoyImplProvider),
  ),
);

final attendanceViewModelProvider =
    NotifierProvider<AttendanceViewModel, AttendanceState>(() {
      return AttendanceViewModel();
    });

final currentTimeProvider = StreamProvider.autoDispose<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

// ================================= Holiday Provider =================================

final holidayDataSourceProvider = Provider(
  (ref) => HolidayDataSource(apiClient: ref.read(apiClientProvider)),
);

final holidayRepositoryProvider = Provider<IHolidayRepository>(
  (ref) =>
      HolidayRepositoryImpl(dataSource: ref.read(holidayDataSourceProvider)),
);

final getHolidaysUsecaseProvider = Provider(
  (ref) => GetHolidaysUsecase(repository: ref.read(holidayRepositoryProvider)),
);

final holidayViewModelProvider =
    NotifierProvider<HolidayViewModel, HolidayState>(HolidayViewModel.new);

// ================================= Leave Provider =================================

final leaveDataSourceProvider = Provider<LeaveDataSource>((ref) {
  return LeaveDataSource(apiClient: ref.read(apiClientProvider));
});

final leaveRepositoryProvider = Provider<LeaveRepositoryImpl>((ref) {
  return LeaveRepositoryImpl(dataSource: ref.read(leaveDataSourceProvider));
});

final submitLeaveUseCaseProvider = Provider<SubmitLeaveUseCase>((ref) {
  return SubmitLeaveUseCase(
    iLeaveRepository: ref.read(leaveRepositoryProvider),
  );
});

final getAllLeaveUseCaseProvider = Provider<GetAllLeaveUsecase>((ref) {
  return GetAllLeaveUsecase(
    iLeaveRepository: ref.read(leaveRepositoryProvider),
  );
});

final editLeaveUsecaseProvider = Provider(
  (ref) => EditLeaveUsecase(repository: ref.read(leaveRepositoryProvider)),
);

final deleteLeaveUsecaseProvider = Provider(
  (ref) => DeleteLeaveUsecase(repository: ref.read(leaveRepositoryProvider)),
);

final leaveViewModelProvider = NotifierProvider<LeaveViewModel, LeaveState>(
  LeaveViewModel.new,
);

// =================================== Overtime Provider ===========================

final overtimeDataSourceProvider = Provider<OvertimeDataSource>((ref) {
  return OvertimeDataSource(apiClient: ref.read(apiClientProvider));
});

final overtimeRepositoryProvider = Provider<OvertimeRepositoryImpl>((ref) {
  return OvertimeRepositoryImpl(
    overtimeDataSource: ref.read(overtimeDataSourceProvider),
  );
});

final overtimeRequestUseCaseProvider = Provider<OvertimeRequestUsecase>((ref) {
  return OvertimeRequestUsecase(
    iOvertimeRepository: ref.read(overtimeRepositoryProvider),
  );
});

final editOvertimeUseCaseProvider = Provider<EditOvertimeUsecase>((ref) {
  return EditOvertimeUsecase(
    iOvertimeRepository: ref.read(overtimeRepositoryProvider),
  );
});

final deleteOvertimeUseCaseProvider = Provider<DeleteOvertimeUsecase>((ref) {
  return DeleteOvertimeUsecase(
    iOvertimeRepository: ref.read(overtimeRepositoryProvider),
  );
});

final getAllOvertimeRequestUseCaseProvider =
    Provider<GetAllOvertimeRequestUsecase>((ref) {
      return GetAllOvertimeRequestUsecase(
        iOvertimeRepository: ref.read(overtimeRepositoryProvider),
      );
    });

final overtimeViewModelProvider =
    NotifierProvider<OvertimeViewModel, OvertimeState>(OvertimeViewModel.new);

// ================================= Missing Attendance Provider ==========================

final missingAttendanceDataSourceProvider = Provider(
  (ref) => MissingAttendanceDataSource(apiClient: ref.read(apiClientProvider)),
);

final missingAttendanceRepositoryProvider = Provider(
  (ref) => MissingAttendanceRepositoryImpl(
    missingAttendanceDataSource: ref.read(missingAttendanceDataSourceProvider),
  ),
);

final createMissingAttendanceUsecaseProvider = Provider(
  (ref) => CreateMissingAttendanceUsecase(
    iMissingAttendanceRepository: ref.read(missingAttendanceRepositoryProvider),
  ),
);

final fetchMissingAttendanceUsecaseProvider = Provider(
  (ref) => FetchMissingAttendanceUsecase(
    iMissingAttendanceRepository: ref.read(missingAttendanceRepositoryProvider),
  ),
);

final editMissingAttendanceUsecaseProvider = Provider(
  (ref) => EditMissingAttendanceUsecase(
    repository: ref.read(missingAttendanceRepositoryProvider),
  ),
);

final deleteMissingAttendanceUsecaseProvider = Provider(
  (ref) => DeleteMissingAttendanceUsecase(
    repository: ref.read(missingAttendanceRepositoryProvider),
  ),
);

final missingAttendanceViewModelProvider =
    NotifierProvider<MissingAttendanceViewModel, MissingAttendanceState>(() {
      return MissingAttendanceViewModel();
    });

// ================================= Shifts Provider =================================

final shiftsDataSourceProvider = Provider<ShiftsDataSource>((ref) {
  return ShiftsDataSource(apiClient: ref.read(apiClientProvider));
});

final shiftsRepositoryProvider = Provider<ShiftsRepositoryImpl>((ref) {
  return ShiftsRepositoryImpl(
    shiftsDataSource: ref.read(shiftsDataSourceProvider),
  );
});

final getUserShiftUsecaseProvider = Provider<GetUserShiftUsecase>((ref) {
  return GetUserShiftUsecase(
    iShiftRepository: ref.read(shiftsRepositoryProvider),
  );
});

final shiftsViewModelProvider = NotifierProvider<ShiftsViewModel, ShiftsState>(
  ShiftsViewModel.new,
);

final tokenLocalDataSourceProvider = Provider<TokenLocalDataSource>(
  (ref) => SecureTokenLocalDataSource(),
);
final biometricLocalDataSourceProvider = Provider<BiometricLocalDataSource>(
  (ref) => DeviceBiometricLocalDataSource(
    authentication: ref.read(localAuthProvider),
  ),
);
final authSessionLocalDataSourceProvider = Provider<AuthSessionLocalDataSource>(
  (ref) => SavedAuthSessionLocalDataSource(
    preferences: ref.read(appSharedPrefsProvider),
  ),
);
final getBiometricStatusUsecaseProvider = Provider(
  (ref) => GetBiometricStatusUsecase(ref.read(authRepositoryImplProvider)),
);
final enableBiometricLoginUsecaseProvider = Provider(
  (ref) => EnableBiometricLoginUsecase(ref.read(authRepositoryImplProvider)),
);
final loginWithBiometricsUsecaseProvider = Provider(
  (ref) => LoginWithBiometricsUsecase(ref.read(authRepositoryImplProvider)),
);
final disableBiometricAndLogoutUsecaseProvider = Provider(
  (ref) =>
      DisableBiometricAndLogoutUsecase(ref.read(authRepositoryImplProvider)),
);

final clearExpiredSessionUsecaseProvider = Provider(
  (ref) => ClearExpiredSessionUsecase(ref.read(authRepositoryImplProvider)),
);
