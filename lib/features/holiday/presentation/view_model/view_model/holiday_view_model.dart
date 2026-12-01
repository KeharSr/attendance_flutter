import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/holiday/domain/usecase/get_holidays_usecase.dart';
import 'package:attendance_flutter/features/holiday/presentation/view_model/state/holiday_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HolidayViewModel extends Notifier<HolidayState> {
  @override
  HolidayState build() => const HolidayState();

  Future<void> getHolidays() async {
    if (state.isLoading) return;
    final organizationId =
        ref.read(authViewModelProvider).user?.organizationId ??
        ref.read(appSharedPrefsProvider).getOrganizationId() ??
        '';
    state = HolidayState(isLoading: true, holidays: state.holidays);
    final result = await ref
        .read(getHolidaysUsecaseProvider)
        .call(GetHolidaysParams(organizationId: organizationId));
    if (!ref.mounted) return;
    result.fold(
      (failure) => state = HolidayState(
        holidays: state.holidays,
        errorMessage: failure.message,
      ),
      (holidays) => state = HolidayState(holidays: holidays),
    );
  }
}
