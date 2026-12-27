import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/styled_request_ui.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_schedule.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_week_strip.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The shift the user is on now.
class CurrentShiftCard extends StatelessWidget {
  const CurrentShiftCard({required this.schedule, super.key});
  final ShiftSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final progress = schedule.progress;
    final daysLeft = schedule.daysLeft;
    final hasDays = schedule.weekdays.isNotEmpty;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.accentLight,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasDays) ...[
                  Text(
                    schedule.worksToday
                        ? 'You work today'
                        : 'Today is your day off',
                    style: AppText.label.copyWith(color: AppColors.accent),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(schedule.shift.shiftName, style: AppText.title),
                const SizedBox(height: 2),
                Text(_hoursLabel(schedule), style: AppText.heading),
                const SizedBox(height: 4),
                Text(_datesLabel(schedule), style: AppText.caption),
                if (progress != null && daysLeft != null) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: AppRadius.control,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: AppColors.accent,
                      backgroundColor: AppColors.surface,
                      semanticsLabel: 'Shift period completed',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    daysLeft == 0
                        ? 'Last day of this shift'
                        : '${_days(daysLeft)} left',
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Working days', style: AppText.label),
                const SizedBox(height: 10),
                _WorkingDays(schedule: schedule, today: schedule.today.weekday),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _LateAllowance(minutes: schedule.shift.allowLateMinutes),
          ),
        ],
      ),
    );
  }
}

/// An upcoming or finished shift.
class ShiftCard extends StatelessWidget {
  const ShiftCard({required this.schedule, super.key});
  final ShiftSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final days = schedule.daysUntilStart;
    final upcoming = schedule.status == ShiftStatus.upcoming;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(schedule.shift.shiftName, style: AppText.heading),
          const SizedBox(height: 2),
          Text(_hoursLabel(schedule), style: AppText.label),
          const SizedBox(height: 2),
          Text(_datesLabel(schedule), style: AppText.caption),
          if (upcoming && days != null) ...[
            const SizedBox(height: 2),
            Text(
              days == 1 ? 'Starts tomorrow' : 'Starts in ${_days(days)}',
              style: AppText.caption.copyWith(color: AppColors.accent),
            ),
          ],
          const SizedBox(height: 14),
          _WorkingDays(schedule: schedule, muted: true),
          const SizedBox(height: 14),
          _LateAllowance(minutes: schedule.shift.allowLateMinutes),
        ],
      ),
    );
  }
}

class _WorkingDays extends StatelessWidget {
  const _WorkingDays({required this.schedule, this.today, this.muted = false});
  final ShiftSchedule schedule;
  final int? today;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    if (schedule.weekdays.isEmpty) {
      return const Text('No working days set', style: AppText.caption);
    }
    return ShiftWeekStrip(
      weekdays: schedule.weekdays,
      today: today,
      muted: muted,
    );
  }
}

class _LateAllowance extends StatelessWidget {
  const _LateAllowance({required this.minutes});
  final num minutes;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(LucideIcons.clock, size: 18, color: AppColors.muted),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          minutes > 0
              ? 'You can clock in up to ${NumberFormat('0.##').format(minutes)} min late'
              : 'No late clock-in allowance',
          style: AppText.caption,
        ),
      ),
    ],
  );
}

String _days(int count) => '$count ${count == 1 ? 'day' : 'days'}';

String _hoursLabel(ShiftSchedule schedule) => styledRequestRange(
  schedule.shift.shiftStartTime,
  schedule.shift.shiftEndTime,
);

String _datesLabel(ShiftSchedule schedule) {
  final (start, end) = (schedule.start, schedule.end);
  if (start != null && end != null) return leaveDatesLabel(start, end);
  final from = styledRequestDate(schedule.shift.startDate);
  final until = schedule.shift.endDate;
  return until == null ? 'From $from' : '$from – ${styledRequestDate(until)}';
}
