import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/core/service/location/geo_location.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/clockin_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/clockout_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/state/attendance_state.dart';
import 'package:attendance_flutter/features/holiday/domain/usecase/get_holidays_usecase.dart';
import 'package:attendance_flutter/features/shifts/domain/shift_lateness.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class AttendanceViewModel extends Notifier<AttendanceState> {
  @override
  AttendanceState build() {
    return AttendanceState.initial();
  }

  /// How late a clock-in would be right now, or null when one can't start yet.
  /// A failed check counts as on time: the server decides at clock-in anyway.
  Future<int?> checkLateMinutes() async {
    if (state.isLoading || state.isFetchingToday) return null;
    final now = ref.read(currentTimeProvider).value ?? DateTime.now();
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    var minutes = 0;
    try {
      final prefs = ref.read(appSharedPrefsProvider);
      final shift = await ref
          .read(getUserShiftUsecaseProvider)
          .call(GetUserShiftsParams(userId: prefs.getUserId() ?? ''));
      if (!ref.mounted) return null;
      minutes = shiftLateMinutes(shift.getOrElse(() => null), now);
      if (minutes > 0) {
        final holidays = await ref
            .read(getHolidaysUsecaseProvider)
            .call(
              GetHolidaysParams(
                organizationId: prefs.getOrganizationId() ?? '',
              ),
            );
        if (!ref.mounted) return null;
        final today = nepalDate(now);
        DateTime day(DateTime date) =>
            DateTime.utc(date.year, date.month, date.day);
        final isHoliday = holidays
            .getOrElse(() => [])
            .any(
              (holiday) =>
                  !today.isBefore(day(holiday.holidayStartDate)) &&
                  !today.isAfter(day(holiday.holidayEndDate)),
            );
        if (isHoliday) minutes = 0;
      }
    } catch (_) {
      if (!ref.mounted) return null;
    }
    state = state.copyWith(isLoading: false);
    return minutes;
  }

  /// Pass [lateReason] when the user is late; it is sent with the clock-in.
  /// Returns the late minutes when the server still needs a reason, else null.
  Future<int?> clockInAttendance({String? lateReason}) async {
    if (state.isLoading || state.isFetchingToday) return null;
    final record = state.attendance;
    final now = ref.read(currentTimeProvider).value ?? DateTime.now();
    if (record != null && record.isForDate(now)) {
      state = state.copyWith(
        successMessage: null,
        errorMessage: record.checkout != null
            ? 'Attendance is completed for today. You can clock in tomorrow.'
            : 'You have already clocked in today.',
      );
      return null;
    }
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final clockInUseCase = ref.read(clockInUseCaseProvider);
      final Position position = await GeoLocation.getCurrentLocation();

      final result = await clockInUseCase.call(
        ClockInParams(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
          lateReason: lateReason,
        ),
      );

      if (!ref.mounted) return null;

      return await result.fold<Future<int?>>(
        (failure) async {
          if (failure is LateReasonRequiredFailure) {
            state = state.copyWith(isLoading: false);
            return failure.lateMinutes;
          }
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          );
          return null;
        },
        (clockIn) async {
          var attendance = clockIn;
          var reasonFailed = false;
          if (lateReason != null && clockIn.needsLateReason) {
            final saved = await ref
                .read(submitLateReasonUsecaseProvider)
                .call(lateReason);
            if (!ref.mounted) return null;
            reasonFailed = saved.isLeft();
            attendance = saved.getOrElse(() => clockIn);
          }
          state = state.copyWith(
            isLoading: false,
            successMessage: reasonFailed ? null : 'Clock-In successful',
            errorMessage: reasonFailed
                ? 'You are clocked in, but your late reason was not sent.'
                : null,
            hasLoadedToday: true,
            todayErrorMessage: null,
            attendance: attendance,
          );
          return null;
        },
      );
    } catch (error) {
      if (!ref.mounted) return null;
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      return null;
    }
  }

  Future<void> clockOutAttendance() async {
    if (state.isLoading || state.isFetchingToday) return;
    final record = state.attendance;
    final now = ref.read(currentTimeProvider).value ?? DateTime.now();
    if (record != null && record.isForDate(now) && record.checkout != null) {
      state = state.copyWith(
        successMessage: null,
        errorMessage: 'You have already clocked out today.',
      );
      return;
    }
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final clockOutUseCase = ref.read(clockOutUseCaseProvider);
      final Position position = await GeoLocation.getCurrentLocation();

      final result = await clockOutUseCase.call(
        ClockOutParams(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracy: position.accuracy,
        ),
      );

      if (!ref.mounted) return;

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          );
        },
        (clockIn) {
          state = state.copyWith(
            isLoading: false,
            successMessage: 'Clock-out successful',
            hasLoadedToday: true,
            todayErrorMessage: null,
            attendance: clockIn,
          );
        },
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  /// Sends today's late reason. Returns an error message, or null when saved.
  Future<String?> submitLateReason(String reason) async {
    final result = await ref.read(submitLateReasonUsecaseProvider).call(reason);
    if (!ref.mounted) return null;
    return result.fold((failure) => failure.message, (attendance) {
      state = state.copyWith(attendance: attendance);
      return null;
    });
  }

  Future<void> todayAttendance() async {
    if (state.isLoading || state.isFetchingToday) return;
    state = state.copyWith(
      isFetchingToday: true,
      todayErrorMessage: null,
      successMessage: null,
    );

    try {
      final result = await ref.read(todayAttendanceUsecaseProvider).call();
      if (!ref.mounted) return;
      result.fold(
        (failure) => state = state.copyWith(
          isFetchingToday: false,
          todayErrorMessage: failure.message,
        ),
        (attendance) => state = state.copyWith(
          isFetchingToday: false,
          hasLoadedToday: true,
          todayErrorMessage: null,
          attendance: attendance,
        ),
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isFetchingToday: false,
        todayErrorMessage: error.toString(),
      );
    }
  }
}
