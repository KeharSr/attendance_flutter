import 'dart:async';

import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/core/service/shared_prefs/app_shared_prefs.dart';
import 'package:attendance_flutter/features/auth/data/data_source/auth_session_local_data_source.dart';
import 'package:attendance_flutter/features/auth/data/model/auth_api_model.dart';
import 'package:attendance_flutter/features/holiday/data/data_source/holiday_data_source.dart';
import 'package:attendance_flutter/features/holiday/data/model/holiday_model.dart';
import 'package:attendance_flutter/features/holiday/data/repository/holiday_repository_impl.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/domain/repository/holiday_repository.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_calendar_data_source.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_section.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_colors.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

const _organizationId = '568e88d7-ccdf-4bdc-957b-35897907451e';
final _json = <String, dynamic>{
  'id': 'holiday-id',
  'organization_id': _organizationId,
  'holiday_name': 'New Year',
  'holiday_start_date': '2027-01-01',
  'holiday_end_date': '2027-01-01',
};

class _Repository implements IHolidayRepository {
  int calls = 0;
  String? organizationId;
  Completer<Either<Failure, List<HolidayEntity>>>? pending;
  Either<Failure, List<HolidayEntity>> result = const Right([]);

  @override
  Future<Either<Failure, List<HolidayEntity>>> getHolidays({
    required String organizationId,
  }) async {
    calls++;
    this.organizationId = organizationId;
    return pending == null ? result : pending!.future;
  }
}

void main() {
  test(
    'holiday endpoint and response handle success, empty and invalid data',
    () async {
      final api = ApiClient();
      addTearDown(() => api.dio.close(force: true));
      api.dio.interceptors.clear();
      Object payload = {
        'success': true,
        'data': [_json],
      };
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.method, 'GET');
            expect(
              options.path,
              '${ApiEndpoints.baseUrl}/user/holidays/$_organizationId',
            );
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: payload),
            );
          },
        ),
      );
      final repository = HolidayRepositoryImpl(
        dataSource: HolidayDataSource(apiClient: api),
      );
      final result = await repository.getHolidays(
        organizationId: _organizationId,
      );
      final holiday = result.getOrElse(() => []).single;
      expect(holiday.holidayName, 'New Year');
      expect(holiday.holidayStartDate, DateTime(2027, 1, 1));
      payload = {'success': true, 'data': []};
      expect(
        (await repository.getHolidays(organizationId: _organizationId))
            .getOrElse(() => []),
        isEmpty,
      );
      payload = {'success': true, 'data': {}};
      expect(
        (await repository.getHolidays(organizationId: _organizationId))
            .isLeft(),
        isTrue,
      );
      payload = {'success': false, 'message': 'Access denied', 'data': []};
      expect(
        await repository.getHolidays(organizationId: _organizationId),
        const Left<Failure, List<HolidayEntity>>(
          ServerFailure(message: 'Access denied', statusCode: 200),
        ),
      );
    },
  );

  test('calendar includes single-day and multi-day inclusive end dates', () {
    final single = HolidayModel.fromJson(_json).toEntity();
    final multi = HolidayModel.fromJson({
      ..._json,
      'holiday_end_date': '2027-01-03',
    }).toEntity();
    final appointments = HolidayCalendarDataSource([single, multi])
        .appointments!
        .cast<Appointment>();
    expect(appointments.first.isAllDay, isTrue);
    expect(appointments.first.color, HolidayColors.red);
    expect(appointments.first.startTime, DateTime(2027, 1, 1));
    expect(appointments.first.endTime, DateTime(2027, 1, 1, 23, 59, 59));
    expect(appointments.last.endTime, DateTime(2027, 1, 3, 23, 59, 59));
    expect(
      () => HolidayModel.fromJson({..._json, 'holiday_end_date': '2026-12-31'}),
      throwsFormatException,
    );
  });

  test(
    'organization survives saved sign-in and clears between accounts',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppSharedPrefs(
        sharedPreferences: await SharedPreferences.getInstance(),
      );
      final session = SavedAuthSessionLocalDataSource(preferences: prefs);
      final user = AuthApiModel.fromJson({
        'id': 'employee',
        'name': 'Employee',
        'phone': '123',
        'organization_id': _organizationId,
      }).toEntity();
      await session.saveUser(user);
      expect(session.getSavedUser()?.organizationId, _organizationId);
      await prefs.saveUserSession(userId: 'other', name: 'Other', phone: '456');
      expect(prefs.getOrganizationId(), isNull);
      await session.saveUser(user);
      await session.clear();
      expect(prefs.getOrganizationId(), isNull);
    },
  );

  test('view model guards duplicate requests, retries, and handles missing organization', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsKeys.organizationIdKey: _organizationId,
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = _Repository()..pending = Completer();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        holidayRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(holidayViewModelProvider.notifier);
    final request = notifier.getHolidays();
    expect(container.read(holidayViewModelProvider).isLoading, isTrue);
    await notifier.getHolidays();
    expect(repository.calls, 1);
    expect(repository.organizationId, _organizationId);
    repository.pending!.complete(const Left(ServerFailure(message: 'Offline')));
    await request;
    expect(container.read(holidayViewModelProvider).errorMessage, 'Offline');
    repository.pending = null;
    repository.result = Right([HolidayModel.fromJson(_json).toEntity()]);
    await notifier.getHolidays();
    expect(
      container.read(holidayViewModelProvider).holidays.single.holidayName,
      'New Year',
    );
    expect(container.read(holidayViewModelProvider).errorMessage, isNull);
    await prefs.remove(SharedPrefsKeys.organizationIdKey);
    container.invalidate(holidayViewModelProvider);
    await container.read(holidayViewModelProvider.notifier).getHolidays();
    expect(repository.calls, 2);
    expect(
      container.read(holidayViewModelProvider).errorMessage,
      contains('organization'),
    );
    expect(container.read(holidayViewModelProvider).holidays, isEmpty);
  });

  testWidgets('holiday section renders a month calendar at narrow widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: HolidaySection())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Holidays'), findsOneWidget);
    expect(find.text('No holidays have been announced yet.'), findsOneWidget);
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.month,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('calendar selection shows inclusive multi-day holiday details', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsKeys.organizationIdKey: _organizationId,
    });
    final prefs = await SharedPreferences.getInstance();
    final now = DateUtils.dateOnly(DateTime.now());
    final repository = _Repository()
      ..result = Right([
        HolidayEntity(
          id: 'range',
          organizationId: _organizationId,
          holidayName: 'Organization break',
          holidayStartDate: now,
          holidayEndDate: DateTime(now.year, now.month, now.day + 2),
        ),
      ]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        holidayRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await container.read(holidayViewModelProvider.notifier).getHolidays();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: HolidaySection())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Organization break'), findsOneWidget);
    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    calendar.controller!.selectedDate = DateTime(
      now.year,
      now.month,
      now.day + 2,
    );
    await tester.pumpAndSettle();
    expect(find.text('Organization break'), findsOneWidget);
    calendar.controller!.selectedDate = DateTime(
      now.year,
      now.month,
      now.day + 3,
    );
    await tester.pumpAndSettle();
    expect(find.text('Organization break'), findsNothing);
    expect(find.text('No holidays on this date.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
