import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/core/service/shared_prefs/app_shared_prefs.dart';
import 'package:attendance_flutter/features/dashboard/data/data_source/attendance_data_source.dart';
import 'package:attendance_flutter/features/dashboard/data/repository/attendance_repository_impl.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/clockin_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/submit_late_reason_usecase.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/today_attendance_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/dashboard_home_view.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/widgets/late_reason.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/domain/repository/holiday_repository.dart';
import 'package:attendance_flutter/features/holiday/domain/usecase/get_holidays_usecase.dart';
import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:attendance_flutter/features/shifts/domain/shift_lateness.dart';
import 'package:attendance_flutter/features/shifts/domain/usecase/get_user_shift_usecase.dart';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/attendance_repository_stub.dart';
import 'helpers/shift_repository_stub.dart';

/// 8:25 AM in Nepal on Sunday 27 December, 25 minutes into the shift.
final _now = DateTime.utc(2026, 12, 27, 2, 40);

AttendanceEntity _record({int late = 25, String? reason}) => AttendanceEntity(
  id: '1',
  userId: '7',
  checkIn: '2026-12-27T08:25:00',
  workDate: '2026-12-27',
  lateMinutes: late,
  lateReason: reason,
);

const _shift = ShiftsEntity(
  id: '1',
  shiftId: '1',
  startDate: '2026-12-01',
  shiftName: 'Daily Shift',
  shiftStartTime: '08:00:00',
  shiftEndTime: '18:00:00',
  workingDays: [0, 1, 2, 3, 4, 5],
  allowLateMinutes: 15,
);

class _Holidays implements IHolidayRepository {
  _Holidays(this.holidays);
  final List<HolidayEntity> holidays;

  @override
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({
    required String organizationId,
  }) async => Right(holidays);
}

void _mockLocation(WidgetTester tester) {
  const channel = MethodChannel('flutter.baseflow.com/geolocator');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    channel,
    (call) async => switch (call.method) {
      'isLocationServiceEnabled' => true,
      'checkPermission' => 2,
      'getCurrentPosition' => {
        'latitude': 27.7,
        'longitude': 85.3,
        'accuracy': 5.0,
        'timestamp': _now.millisecondsSinceEpoch,
      },
      _ => null,
    },
  );
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

Future<void> _pump(
  WidgetTester tester,
  StubAttendanceRepository repo, {
  Either<Failure, ShiftsEntity?> shift = const Right(_shift),
  List<HolidayEntity> holidays = const [],
}) async {
  _mockLocation(tester);
  SharedPreferences.setMockInitialValues({
    SharedPrefsKeys.organizationIdKey: 'org-1',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentTimeProvider.overrideWith((ref) => Stream.value(_now)),
        getUserShiftUsecaseProvider.overrideWithValue(
          GetUserShiftUsecase(iShiftRepository: StubShiftRepository(shift)),
        ),
        getHolidaysUsecaseProvider.overrideWithValue(
          GetHolidaysUsecase(repository: _Holidays(holidays)),
        ),
        clockInUseCaseProvider.overrideWithValue(
          ClockinUsecase(iAttendanceRepository: repo),
        ),
        todayAttendanceUsecaseProvider.overrideWithValue(
          TodayAttendanceUsecase(iAttendanceRepository: repo),
        ),
        submitLateReasonUsecaseProvider.overrideWithValue(
          SubmitLateReasonUsecase(iAttendanceRepository: repo),
        ),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: DashboardHomeView()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('late time is readable', () {
    expect(lateDurationLabel(25), '25 min');
    expect(lateDurationLabel(70), '1h 10m');
  });

  test('sends the reason to the agreed API path', () async {
    final api = ApiClient();
    addTearDown(() => api.dio.close(force: true));
    api.dio.interceptors.clear();
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'PATCH');
          expect(options.path, ApiEndpoints.lateReason);
          expect(options.data, {'lateReason': 'Heavy traffic'});
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'success': true,
                'data': {
                  'id': '1',
                  'user_id': '7',
                  'check_in': '2026-12-27T08:25:00',
                  'work_date': '2026-12-27',
                  'late_minutes': 25,
                  'late_reason': 'Heavy traffic',
                },
              },
            ),
          );
        },
      ),
    );
    final repository = AttendanceRepositoryImpl(
      attendanceDataSource: AttendanceDataSource(apiClient: api),
    );
    expect(
      await repository.submitLateReason(reason: 'Heavy traffic'),
      Right<Failure, AttendanceEntity>(_record(reason: 'Heavy traffic')),
    );
  });

  test('lateness follows the backend rules', () {
    int late(int hour, int minute, {int day = 27}) => shiftLateMinutes(
      _shift,
      DateTime.utc(
        2026,
        12,
        day,
        hour,
        minute,
      ).subtract(const Duration(hours: 5, minutes: 45)),
    );
    expect(late(7, 50), 0);
    expect(late(8, 15), 0); // The last allowed minute.
    expect(late(8, 16), 16); // Counted from the shift start.
    expect(late(9, 10, day: 26), 0); // Saturday is off.
    expect(shiftLateMinutes(null, _now), 0);
  });

  Future<void> tapClockIn(WidgetTester tester) async {
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Clock in'));
    await tester.tap(find.widgetWithText(FilledButton, 'Clock in'));
    await tester.pumpAndSettle();
  }

  final dialogClockIn = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Clock in'),
  );

  testWidgets('a late user cannot clock in without a reason', (tester) async {
    final repo = StubAttendanceRepository()
      ..clockInResult = Right(_record())
      ..lateReasonResult = Right(_record(reason: 'Heavy traffic'));
    await _pump(tester, repo);
    await tapClockIn(tester);
    expect(find.text('You are 25 min late'), findsOneWidget);
    await tester.tap(dialogClockIn);
    await tester.pumpAndSettle();
    expect(find.text('Please add a reason.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.clockIns, 0);

    await tapClockIn(tester);
    await tester.enterText(find.byType(TextFormField), 'Heavy traffic');
    await tester.tap(dialogClockIn);
    await tester.pumpAndSettle();
    expect(repo.clockIns, 1);
    expect(repo.clockInReasons, ['Heavy traffic']);
    expect(repo.lateReasons, ['Heavy traffic']);
    expect(find.text('Clock-In successful'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LateReasonCard), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('keeps the reason when the clock-in fails', (tester) async {
    final repo = StubAttendanceRepository()
      ..clockInResult = const Left(ServerFailure(message: 'Too far away'));
    await _pump(tester, repo);
    await tapClockIn(tester);
    await tester.enterText(find.byType(TextFormField), 'Heavy traffic');
    await tester.tap(dialogClockIn);
    await tester.pumpAndSettle();
    expect(find.text('Too far away'), findsOneWidget);
    expect(repo.lateReasons, isEmpty);
    await tapClockIn(tester);
    expect(find.text('Heavy traffic'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('offers to resend a reason that failed after the clock-in', (
    tester,
  ) async {
    final repo = StubAttendanceRepository()
      ..clockInResult = Right(_record())
      ..lateReasonResult = const Left(ServerFailure(message: 'Offline'));
    await _pump(tester, repo);
    await tapClockIn(tester);
    await tester.enterText(find.byType(TextFormField), 'Heavy traffic');
    await tester.tap(dialogClockIn);
    await tester.pumpAndSettle();
    expect(find.text('Send reason'), findsOneWidget);
    expect(find.text('Heavy traffic'), findsOneWidget);
    repo.lateReasonResult = Right(_record(reason: 'Heavy traffic'));
    await tester.tap(find.text('Send reason'));
    await tester.pumpAndSettle();
    expect(find.byType(LateReasonCard), findsNothing);
    expect(repo.clockIns, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('clocks in directly on a holiday or without a shift', (
    tester,
  ) async {
    final holiday = HolidayEntity(
      id: '1',
      organizationId: 'org-1',
      holidayName: 'Holiday',
      holidayStartDate: DateTime(2026, 12, 26),
      holidayEndDate: DateTime(2026, 12, 27),
    );
    for (final (shift, holidays) in [
      (_shift, [holiday]),
      (null, <HolidayEntity>[]),
    ]) {
      final repo = StubAttendanceRepository()
        ..clockInResult = Right(_record(late: 0));
      await _pump(tester, repo, shift: Right(shift), holidays: holidays);
      await tapClockIn(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(repo.clockIns, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('asks and retries when the server refuses without a reason', (
    tester,
  ) async {
    final repo = StubAttendanceRepository()
      ..requiresLateReason = true
      ..clockInResult = Right(_record(reason: 'Heavy traffic'));
    await _pump(
      tester,
      repo,
      shift: const Left(ServerFailure(message: 'Offline')),
    );
    await tapClockIn(tester);
    expect(find.text('You are 25 min late'), findsOneWidget);
    expect(repo.clockIns, 0);
    await tester.enterText(find.byType(TextFormField), 'Heavy traffic');
    await tester.tap(dialogClockIn);
    await tester.pumpAndSettle();
    expect(repo.clockInReasons, [null, 'Heavy traffic']);
    expect(repo.clockIns, 1);
    expect(repo.lateReasons, isEmpty);
    expect(find.text('Clock-In successful'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('reads the server refusal and sends the reason with clock-in', () async {
    final api = ApiClient();
    addTearDown(() => api.dio.close(force: true));
    api.dio.interceptors.clear();
    final bodies = <Object?>[];
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          bodies.add((options.data as Map)['lateReason']);
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: options,
                statusCode: 422,
                data: <String, dynamic>{
                  'success': false,
                  'message': 'Add a reason',
                  'data': {'code': 'LATE_REASON_REQUIRED', 'late_minutes': 25},
                },
              ),
            ),
          );
        },
      ),
    );
    final repository = AttendanceRepositoryImpl(
      attendanceDataSource: AttendanceDataSource(apiClient: api),
    );
    for (final reason in [null, 'Heavy traffic']) {
      expect(
        await repository.clockInEvent(
          latitude: 1,
          longitude: 1,
          accuracy: 5,
          lateReason: reason,
        ),
        const Left<Failure, AttendanceEntity>(
          LateReasonRequiredFailure(message: 'Add a reason', lateMinutes: 25),
        ),
      );
    }
    expect(bodies, [null, 'Heavy traffic']);
  });

  testWidgets('asks afterwards when only the server found it late', (
    tester,
  ) async {
    final repo = StubAttendanceRepository()..clockInResult = Right(_record());
    await _pump(
      tester,
      repo,
      shift: const Left(ServerFailure(message: 'Offline')),
    );
    await tapClockIn(tester);
    expect(find.text('You were 25 min late'), findsOneWidget);
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.byType(LateReasonCard), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('keeps the text after a failure, then saves on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final repo = StubAttendanceRepository()
      ..result = Right(_record())
      ..lateReasonResult = const Left(ServerFailure(message: 'Offline'));
    await _pump(tester, repo);
    // Opening the app again does not reopen the dialog by itself.
    expect(find.byType(AlertDialog), findsNothing);
    await tester.ensureVisible(find.text('Add reason'));
    await tester.tap(find.text('Add reason'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send reason'));
    await tester.pumpAndSettle();
    expect(find.text('Please add a reason.'), findsOneWidget);
    expect(repo.lateReasons, isEmpty);

    await tester.enterText(find.byType(TextFormField), '  Heavy traffic  ');
    await tester.tap(find.text('Send reason'));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    expect(find.textContaining('Heavy traffic'), findsOneWidget);

    repo.lateReasonResult = Right(_record(reason: 'Heavy traffic'));
    await tester.tap(find.text('Send reason'));
    await tester.pumpAndSettle();
    expect(repo.lateReasons, ['Heavy traffic', 'Heavy traffic']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LateReasonCard), findsNothing);
    expect(find.text('Late reason saved.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shows nothing when on time or already explained', (
    tester,
  ) async {
    for (final record in [_record(late: 0), _record(reason: 'Traffic')]) {
      await _pump(tester, StubAttendanceRepository()..result = Right(record));
      expect(find.byType(LateReasonCard), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
