import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/attendance_history_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/attendance_history_view.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/profile_view.dart';
import 'package:attendance_flutter/features/holiday/presentation/view/holiday_view.dart';
import 'package:attendance_flutter/features/shifts/presentation/view/shifts_view.dart';
import 'package:attendance_flutter/features/settings/presentation/view/settings_view.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/attendance_repository_stub.dart';
import 'helpers/citizenship_stub.dart';
import 'helpers/shift_repository_stub.dart';

void main() {
  testWidgets('settings opens its destinations in order and returns on back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          getUserShiftUsecaseProvider.overrideWithValue(
            GetUserShiftUsecase(iShiftRepository: StubShiftRepository()),
          ),
          getCitizenshipUsecaseProvider.overrideWithValue(
            StubGetCitizenshipUsecase(),
          ),
          attendanceHistoryUsecaseProvider.overrideWithValue(
            AttendanceHistoryUsecase(repository: StubAttendanceRepository()),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: SettingsView())),
      ),
    );
    final titles = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SettingsView),
            matching: find.byType(Text),
          ),
        )
        .map((label) => label.data)
        .toList();
    expect(titles, ['Attendance history', 'My shift', 'Holidays', 'Profile']);
    final destinations = <String, Type>{
      'Attendance history': AttendanceHistoryView,
      'My shift': ShiftsView,
      'Holidays': HolidayView,
      'Profile': ProfileView,
    };
    for (final entry in destinations.entries) {
      await tester.tap(find.widgetWithText(InkWell, entry.key));
      await tester.pumpAndSettle();
      expect(find.byType(entry.value), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
