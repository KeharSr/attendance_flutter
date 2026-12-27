import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/data/data_source/attendance_data_source.dart';
import 'package:attendance_flutter/features/dashboard/data/repository/attendance_repository_impl.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/attendance_history_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/state/attendance_history_record.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/attendance_repository_stub.dart';

void main() {
  test(
    'GET history sends date-only parameters and parses existing model',
    () async {
      final api = ApiClient();
      addTearDown(() => api.dio.close(force: true));
      api.dio.interceptors.clear();
      Object? payload = [
        {
          'id': 'attendance-1',
          'user_id': 'user-1',
          'check_in': '2026-10-02T09:00:00',
          'check_out': '2026-10-02T17:30:00',
          'work_date': '2026-10-02',
          'check_in_latitude': 27.7,
          'check_in_longitude': 85.3,
          'check_in_accuracy_m': 5,
          'auto_clocked_out': true,
          'late_minutes': 25,
          'late_reason': 'Heavy traffic',
        },
        {
          'id': 'attendance-2',
          'user_id': 'user-1',
          'check_in': '2026-10-03T09:00:00',
          'work_date': '2026-10-03',
          'check_in_latitude': 27.7,
          'check_in_longitude': 85.3,
          'check_in_accuracy_m': 5,
        },
        // Created by an approved missing attendance request: no location.
        {
          'id': 'attendance-3',
          'user_id': 'user-1',
          'check_in': '2026-10-04T09:00:00',
          'check_out': '2026-10-04T17:00:00',
          'work_date': '2026-10-04',
          'check_in_latitude': null,
          'check_in_longitude': null,
          'check_in_accuracy_m': null,
        },
      ];
      var fail = false;
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.method, 'GET');
            expect(options.path, ApiEndpoints.attendanceHistory);
            expect(options.queryParameters, {
              'startDate': '2026-10-01',
              'endDate': '2026-10-31',
            });
            final response = Response(
              requestOptions: options,
              statusCode: fail ? 403 : 200,
              data: fail ? {'message': 'Access denied'} : {'data': payload},
            );
            if (fail) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: response,
                  type: DioExceptionType.badResponse,
                ),
              );
            } else {
              handler.resolve(response);
            }
          },
        ),
      );
      final usecase = AttendanceHistoryUsecase(
        repository: AttendanceRepositoryImpl(
          attendanceDataSource: AttendanceDataSource(apiClient: api),
        ),
      );
      final result = await usecase(DateTime(2026, 10, 18));
      final records = result.getOrElse(() => []);
      expect(records.first.id, 'attendance-1');
      expect(records.first.checkout, '2026-10-02T17:30:00');
      expect(records.first.autoClockedOut, isTrue);
      // Servers without the field must keep working.
      expect(records.first.lateMinutes, 25);
      expect(records.first.lateReason, 'Heavy traffic');
      expect(records[1].autoClockedOut, isFalse);
      expect(records[1].lateMinutes, 0);
      expect(records.length, 3);
      expect(records.last.id, 'attendance-3');
      expect(records.last.checkInLatitude, isNull);
      payload = [];
      final empty = await usecase(DateTime(2026, 10));
      expect(empty.isRight(), isTrue);
      expect(
        empty.getOrElse(() => throw StateError('Expected success')),
        isEmpty,
      );
      payload = {'unexpected': 'shape'};
      expect((await usecase(DateTime(2026, 10))).isLeft(), isTrue);
      fail = true;
      expect(
        await usecase(DateTime(2026, 10)),
        const Left<Failure, List<AttendanceEntity>>(
          ServerFailure(message: 'Access denied', statusCode: 403),
        ),
      );
    },
  );

  test('month ranges include leap days and year boundaries', () async {
    final repo = StubAttendanceRepository();
    final usecase = AttendanceHistoryUsecase(repository: repo);
    await usecase(DateTime(2024, 2, 15));
    await usecase(DateTime(2026, 12, 15));
    expect(repo.historyRanges, [
      (DateTime(2024, 2), DateTime(2024, 2, 29)),
      (DateTime(2026, 12), DateTime(2026, 12, 31)),
    ]);
  });

  AttendanceEntity session({
    String? out,
    String workDate = '2026-10-02',
    String start = '2026-10-02T22:00:00',
  }) => AttendanceEntity(
    id: '1',
    userId: '2',
    checkIn: start,
    checkout: out,
    workDate: workDate,
    checkInLatitude: 0,
    checkInLongitude: 0,
    checkInAccuracyM: 5,
  );

  test('hours use timestamp differences including overnight sessions', () {
    final record = AttendanceHistoryRecord(
      session(out: '2026-10-03T06:30:00'),
      now: DateTime(2026, 10, 3),
    );
    expect(record.worked, const Duration(hours: 8, minutes: 30));
    expect(record.status, AttendanceHistoryStatus.present);
    final invalid = AttendanceHistoryRecord(
      session(out: '2026-10-02T21:00:00'),
      now: DateTime(2026, 10, 3),
    );
    expect(invalid.worked, isNull);
    expect(invalid.status, AttendanceHistoryStatus.missing);
  });

  test('open session today is in progress, older session is missing', () {
    final record = session();
    expect(
      AttendanceHistoryRecord(record, now: DateTime(2026, 10, 2)).status,
      AttendanceHistoryStatus.inProgress,
    );
    expect(
      AttendanceHistoryRecord(record, now: DateTime(2026, 10, 3)).status,
      AttendanceHistoryStatus.missing,
    );
    expect(
      AttendanceHistoryRecord(record, now: DateTime(2026, 10, 2)).worked,
      isNull,
    );
    final invalid = AttendanceHistoryRecord(
      session(start: 'invalid'),
      now: DateTime(2026, 10, 2),
    );
    expect(invalid.status, AttendanceHistoryStatus.missing);
  });

  test('sorts by work date then clock-in time in both directions', () {
    AttendanceHistoryRecord at(String workDate, String start) =>
        AttendanceHistoryRecord(
          session(workDate: workDate, start: start),
          now: DateTime(2026, 10, 5),
        );
    // As text, the 10:00 entry would wrongly sort before the 09:00 one.
    final early = at('2026-10-02', '2026-10-02T09:00:00');
    final late = at('2026-10-02', '2026-10-02 10:00:00');
    final next = at('2026-10-03', '2026-10-03T08:00:00');
    final unreadable = at('invalid', '2026-10-04T08:00:00');
    List<AttendanceHistoryRecord> sorted({required bool latestFirst}) =>
        [late, unreadable, next, early]..sort(
          (a, b) =>
              AttendanceHistoryRecord.compare(a, b, latestFirst: latestFirst),
        );
    expect(sorted(latestFirst: true), [next, late, early, unreadable]);
    expect(sorted(latestFirst: false), [early, late, next, unreadable]);
  });

  test('work date retains its calendar day without a timezone conversion', () {
    final record = AttendanceHistoryRecord(
      session(workDate: '2026-10-02T00:00:00Z'),
      now: DateTime(2026, 10, 2),
    );
    expect(record.date, DateTime(2026, 10, 2));
  });
}
