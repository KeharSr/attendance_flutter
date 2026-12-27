import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:attendance_flutter/features/shifts/presentation/state/shifts_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShiftsViewModel extends Notifier<ShiftsState> {
  @override
  ShiftsState build() => ShiftsState.inital();

  Future<void> getMyShifts({required String userId}) async {
    if (state.isShiftLoading) return;
    state = state.copyWith(
      isShiftLoading: true,
      successMessage: '',
      errorMessage: '',
    );

    final result = await ref
        .read(getUserShiftUsecaseProvider)
        .call(GetUserShiftsParams(userId: userId));

    if (!ref.mounted) return;
    result.fold(
      (failure) {
        state = state.copyWith(
          isShiftLoading: false,
          errorMessage: failure.message,
        );
      },
      (shift) {
        state = state.copyWith(isShiftLoading: false, shift: shift);
      },
    );
  }
}
