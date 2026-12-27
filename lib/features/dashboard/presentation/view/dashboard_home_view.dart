import 'package:intl/intl.dart';
import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';

import 'package:attendance_flutter/features/dashboard/presentation/view_model/widgets/attendance_clock.dart';
import 'package:attendance_flutter/core/common/app_snackbar.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/core/common/empty_widget.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view_model/state/attendance_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardHomeView extends ConsumerStatefulWidget {
  const DashboardHomeView({super.key});

  @override
  ConsumerState<DashboardHomeView> createState() => _DashboardHomeViewState();
}

class _DashboardHomeViewState extends ConsumerState<DashboardHomeView> {
  late final AppLifecycleListener _lifecycle;
  bool _refreshAfterCurrentRequest = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() =>
      ref.read(attendanceViewModelProvider.notifier).todayAttendance();

  void _refreshForNewDay() {
    final attendance = ref.read(attendanceViewModelProvider);
    if (attendance.isLoading || attendance.isFetchingToday) {
      _refreshAfterCurrentRequest = true;
    } else {
      _refresh();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final attendance = ref.watch(attendanceViewModelProvider);
    final now = ref.watch(currentTimeProvider).value ?? DateTime.now();
    final name = ref.read(appSharedPrefsProvider).getUserName()?.trim();
    ref.listen(currentTimeProvider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (before != null &&
          after != null &&
          !DateUtils.isSameDay(before, after)) {
        _refreshForNewDay();
      }
    });
    ref.listen<AttendanceState>(attendanceViewModelProvider, (previous, next) {
      if (_refreshAfterCurrentRequest &&
          !next.isLoading &&
          !next.isFetchingToday) {
        _refreshAfterCurrentRequest = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _refreshForNewDay();
        });
      }
      if (previous?.successMessage != next.successMessage &&
          next.successMessage != null) {
        AppSnackBar.success(context, next.successMessage!);
      }
      if (previous?.errorMessage != next.errorMessage &&
          next.errorMessage != null) {
        AppSnackBar.error(context, next.errorMessage!);
      }
    });
    final record = attendance.attendance;
    final isToday = record?.isForDate(now) ?? false;
    final todayRecord = isToday ? record : null;
    final start = DateTimeUtils.parseBackendDateTime(todayRecord?.checkIn);
    final end = DateTimeUtils.parseBackendDateTime(todayRecord?.checkout);
    final completedToday = todayRecord?.checkout != null;
    final working = start != null && !completedToday;
    final duration = start == null
        ? Duration.zero
        : (end ?? now).difference(start);
    final elapsed = duration.isNegative ? Duration.zero : duration;
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name == null || name.isEmpty
                      ? '$greeting.'
                      : '$greeting, ${name.split(' ').first}.',
                  style: AppText.title,
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('EEEE, d MMMM').format(now),
                  style: AppText.caption,
                ),
                const SizedBox(height: 20),
                if (attendance.todayErrorMessage != null) ...[
                  if (!attendance.hasLoadedToday)
                    AppCard(
                      child: EmptyWidget(
                        message: "Unable to refresh today's attendance",
                        description: attendance.todayErrorMessage,
                        onRetry: attendance.isFetchingToday ? null : _refresh,
                      ),
                    )
                  else
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Unable to refresh today's attendance",
                            style: AppText.heading,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            attendance.todayErrorMessage!,
                            style: AppText.caption,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: attendance.isFetchingToday
                                ? null
                                : _refresh,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                AttendanceClock(
                  now: now,
                  working: working,
                  completed: completedToday,
                  loading: attendance.isLoading || attendance.isFetchingToday,
                  loadingMessage: attendance.isFetchingToday
                      ? "Loading today's attendance..."
                      : 'Verifying location...',
                  elapsed: elapsed,
                  checkIn: start,
                  onToggle:
                      !attendance.hasLoadedToday ||
                          completedToday ||
                          (record != null && !isToday)
                      ? null
                      : () {
                          final notifier = ref.read(
                            attendanceViewModelProvider.notifier,
                          );
                          if (working) {
                            notifier.clockOutAttendance();
                          } else {
                            notifier.clockInAttendance();
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
