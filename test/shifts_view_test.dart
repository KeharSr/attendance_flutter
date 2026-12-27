import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/shifts/data/data_source/shifts_data_source.dart';
import 'package:attendance_flutter/features/shifts/data/repository/shifts_repository_impl.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:attendance_flutter/features/shifts/presentation/view/shifts_view.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_card.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_schedule.dart';
import 'package:dartz/dartz.dart' show Left, Right;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/shift_repository_stub.dart';

ShiftsEntity _shift(int from, int? to) {
  final now = DateTime.now();
  String date(int offset) =>
      DateTimeUtils.dateOnly(DateTime(now.year, now.month, now.day + offset));
  return ShiftsEntity(
    id: '$from',
    shiftId: 'shift-$from',
    startDate: date(from),
    endDate: to == null ? null : date(to),
    shiftName: 'Daily Shift',
    shiftStartTime: '08:00:00',
    shiftEndTime: '18:00:00',
    workingDays: const [0, 1, 2, 3, 4, 5],
    allowLateMinutes: 15,
  );
}

Future<void> _pump(WidgetTester tester, StubShiftRepository repository) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        getUserShiftUsecaseProvider.overrideWithValue(
          GetUserShiftUsecase(iShiftRepository: repository),
        ),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: const ShiftsView()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('schedule covers the first and last day and reads day numbers', () {
    const shift = ShiftsEntity(
      id: '1',
      shiftId: '1',
      startDate: '2026-12-01T00:00:00.000Z',
      endDate: '2026-12-31',
      shiftName: 'Daily Shift',
      shiftStartTime: '08:00:00',
      shiftEndTime: '18:00:00',
      workingDays: [0, 1, 2, 9],
      allowLateMinutes: 0,
    );
    ShiftSchedule on(int month, int day, [int year = 2026]) =>
        ShiftSchedule(shift, today: DateTime(year, month, day, 23));
    expect(on(11, 30).status, ShiftStatus.upcoming);
    expect(on(12, 1).status, ShiftStatus.current);
    expect(on(12, 31).status, ShiftStatus.current);
    expect(on(12, 31).daysLeft, 0);
    expect(on(1, 1, 2027).status, ShiftStatus.past);
    expect(on(12, 1).weekdays, {
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
    });
    expect(on(12, 1).worksToday, isTrue);
    expect(on(12, 2).worksToday, isFalse);
  });

  test('reads the /shifts/me response, and null as no shift', () async {
    final api = ApiClient();
    addTearDown(() => api.dio.close(force: true));
    api.dio.interceptors.clear();
    Object? data = {
      'id': 'assignment-1',
      'user_id': 'user-1',
      'shift_id': 'shift-1',
      'start_date': '2026-12-27',
      'end_date': null,
      'shift_name': 'Daily Shift',
      'shift_start_time': '08:00:00',
      'shift_end_time': '18:00:00',
      'working_days': [0, 1, 2, 3, 4, 5],
      'allow_late_minutes': 15,
    };
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'success': true, 'data': data},
          ),
        ),
      ),
    );
    final repository = ShiftsRepositoryImpl(
      shiftsDataSource: ShiftsDataSource(apiClient: api),
    );
    final result = await repository.getMyShifts(userId: 'user-1');
    final shift = result.getOrElse(() => null)!;
    expect(shift.shiftName, 'Daily Shift');
    expect(shift.endDate, isNull);
    // Sunday to Friday, with Saturday off.
    final schedule = ShiftSchedule(shift, today: DateTime(2026, 12, 27));
    expect(schedule.status, ShiftStatus.current);
    expect(schedule.worksToday, isTrue);
    expect(schedule.weekdays, isNot(contains(DateTime.saturday)));
    data = null;
    final none = await repository.getMyShifts(userId: 'user-1');
    expect(none.getOrElse(() => throw StateError('Expected success')), isNull);
  });

  testWidgets('shows name, hours and an open-ended period', (tester) async {
    await _pump(tester, StubShiftRepository(Right(_shift(0, null))));
    expect(find.text('Daily Shift'), findsOneWidget);
    expect(find.text('8:00 AM – 6:00 PM'), findsOneWidget);
    expect(find.textContaining('From '), findsOneWidget);
    expect(find.textContaining('end date'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('fits each status on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final repository = StubShiftRepository(Right(_shift(-10, 10)));
    await _pump(tester, repository);
    expect(tester.takeException(), isNull);
    expect(find.text('Current shift'), findsOneWidget);
    expect(find.text('10 days left'), findsOneWidget);

    Future<void> refresh() async {
      final done = tester
          .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
          .show();
      await tester.pumpAndSettle();
      await done;
      expect(tester.takeException(), isNull);
    }

    repository.result = Right(_shift(11, 40));
    await refresh();
    expect(find.text('Upcoming shift'), findsOneWidget);
    expect(find.text('Starts in 11 days'), findsOneWidget);
    repository.result = Right(_shift(-60, -31));
    await refresh();
    expect(find.text('Past shift'), findsOneWidget);
    // A shift that is removed must not stay on screen.
    repository.result = const Right(null);
    await refresh();
    expect(find.text('No shift yet'), findsOneWidget);
  });

  testWidgets('shows the empty message', (tester) async {
    final repository = StubShiftRepository();
    await _pump(tester, repository);
    expect(find.text('No shift yet'), findsOneWidget);
    repository.result = Right(_shift(-1, 1));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(CurrentShiftCard), findsOneWidget);
  });

  testWidgets('shows an error and recovers on retry', (tester) async {
    final repository = StubShiftRepository(
      const Left(ServerFailure(message: 'Server is down')),
    );
    await _pump(tester, repository);
    expect(find.text('Server is down'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    repository.result = Right(_shift(-1, 1));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Server is down'), findsNothing);
    expect(find.byType(CurrentShiftCard), findsOneWidget);
  });
}
