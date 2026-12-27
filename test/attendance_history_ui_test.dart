import 'dart:async';

import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:attendance_flutter/features/dashboard/domain/usecase/attendance_history_usecase.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/attendance_history_view.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'helpers/attendance_repository_stub.dart';

AttendanceEntity record(
  DateTime date, {
  bool complete = true,
  bool auto = false,
}) => AttendanceEntity(
  id: 'record-${date.day}',
  userId: 'user-1',
  checkIn: DateTime(date.year, date.month, date.day, 9, 15).toIso8601String(),
  checkout: complete
      ? DateTime(date.year, date.month, date.day, 17, 45).toIso8601String()
      : null,
  workDate: DateFormat('yyyy-MM-dd').format(date),
  checkInLatitude: 27.7,
  checkInLongitude: 85.3,
  checkInAccuracyM: 5,
  autoClockedOut: auto,
);

void main() {
  Widget app(StubAttendanceRepository repo, {double scale = 1}) =>
      ProviderScope(
        overrides: [
          attendanceHistoryUsecaseProvider.overrideWithValue(
            AttendanceHistoryUsecase(repository: repo),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const AttendanceHistoryView(),
        ),
      );

  testWidgets('loads month ranges, real durations, filters, and sort order', (
    tester,
  ) async {
    final repo = StubAttendanceRepository();
    repo.onHistory = (start, end) async => Right([
      record(DateTime(start.year, start.month, 2)),
      record(DateTime(start.year, start.month, 3), complete: false),
    ]);
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.text('8h 30m'), findsWidgets);
    expect(find.text('2 records'), findsOneWidget);
    final initial = repo.historyRanges.single;
    expect(initial.$1.day, 1);
    expect(initial.$2, DateTime(initial.$1.year, initial.$1.month + 1, 0));
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(
      repo.historyRanges.last.$1,
      DateTime(initial.$1.year, initial.$1.month - 1),
    );
    final table = tester.widget<DataTable>(find.byType(DataTable));
    expect(table.columns.map((column) => (column.label as Text).data), [
      'Date',
      'Clock in',
      'Clock out',
      'Worked',
      'Status',
    ]);
    await tester.tap(find.byTooltip('Filter by status'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(PopupMenuItem<String>, 'Missing entry'),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 record'), findsOneWidget);
    expect(tester.widget<DataTable>(find.byType(DataTable)).rows.length, 1);
    expect(find.byTooltip('Clock-out entry is missing.'), findsOneWidget);
    await tester.tap(find.text('Latest first'));
    await tester.pumpAndSettle();
    expect(find.text('Oldest first'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter by status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    expect(tester.widget<DataTable>(find.byType(DataTable)).rows.length, 2);
    expect(repo.historyRanges.length, 2); // Filtering/sorting stay local.
    expect(tester.takeException(), isNull);
  });

  testWidgets('marks automatic clock-outs and explains them', (tester) async {
    final repo = StubAttendanceRepository();
    var auto = true;
    repo.onHistory = (start, _) async => Right([
      record(DateTime(start.year, start.month, 2), auto: auto),
      record(DateTime(start.year, start.month, 3)),
    ]);
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.text('5:45 PM  Auto'), findsOneWidget);
    expect(find.text('5:45 PM'), findsOneWidget);
    expect(find.textContaining("You didn't clock out"), findsOneWidget);
    // An approved correction removes the mark on the server.
    auto = false;
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Auto'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading, retry, empty response, and pull-to-refresh', (
    tester,
  ) async {
    final pending = Completer<Either<Failure, List<AttendanceEntity>>>();
    final repo = StubAttendanceRepository()
      ..onHistory = (_, _) => pending.future;
    await tester.pumpWidget(app(repo));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(const Left(ServerFailure(message: 'Offline')));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Hours worked'), findsNothing);
    repo.onHistory = (_, _) async => const Right([]);
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No records found'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repo.historyRanges.length, 3);
    repo.onHistory = (_, _) async =>
        const Left(ServerFailure(message: 'Refresh failed'));
    final refresh = tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
        .show();
    await tester.pumpAndSettle();
    await refresh;
    expect(find.text('Refresh failed'), findsOneWidget);
    expect(repo.historyRanges.length, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('late response cannot replace the selected month', (
    tester,
  ) async {
    final pending = Completer<Either<Failure, List<AttendanceEntity>>>();
    final repo = StubAttendanceRepository();
    repo.onHistory = (start, _) => repo.historyRanges.length == 1
        ? pending.future
        : Future.value(Right([record(DateTime(start.year, start.month, 2))]));
    await tester.pumpWidget(app(repo));
    await tester.pump();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('1 record'), findsOneWidget);
    pending.complete(const Right([]));
    await tester.pumpAndSettle();
    expect(find.text('1 record'), findsOneWidget);
    expect(find.text('No records found'), findsNothing);
  });

  testWidgets('picker and records fit narrow screens with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = StubAttendanceRepository();
    repo.onHistory = (start, _) async =>
        Right([record(DateTime(start.year, start.month, 2))]);
    await tester.pumpWidget(app(repo, scale: 1.8));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    await tester.tap(find.text(DateFormat.yMMM().format(now)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jan'));
    await tester.pumpAndSettle();
    expect(
      find.text(DateFormat.yMMM().format(DateTime(now.year))),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byType(DataTable));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-800, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('8h 30m'), findsWidgets);
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.controller!.offset, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
