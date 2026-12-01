import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_calendar_data_source.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class HolidaySection extends ConsumerStatefulWidget {
  const HolidaySection({
    super.key,
    this.showHeader = true,
    this.showCard = true,
    this.calendarHeight = 342,
  });

  final bool showHeader;
  final bool showCard;
  final double calendarHeight;
  @override
  ConsumerState<HolidaySection> createState() => _HolidaySectionState();
}

class _HolidaySectionState extends ConsumerState<HolidaySection> {
  final _controller = CalendarController();
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(holidayViewModelProvider);
    final selectedHolidays = state.holidays
        .where((holiday) => _includesDate(holiday, _selectedDate))
        .toList();
    return Container(
      padding: widget.showCard ? const EdgeInsets.all(16) : EdgeInsets.zero,
      decoration: widget.showCard
          ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: HolidayColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x05000000),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showHeader) ...[
            const Row(
              children: [
                Icon(
                  LucideIcons.calendarDays,
                  size: 20,
                  color: HolidayColors.red,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Holidays',
                    style: TextStyle(
                      color: HolidayColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Your organization\'s days off, at a glance.',
              style: TextStyle(
                color: HolidayColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (state.isLoading) ...[
            const LinearProgressIndicator(
              color: HolidayColors.red,
              backgroundColor: HolidayColors.redLight,
              minHeight: 2,
            ),
            const SizedBox(height: 12),
          ],
          if (state.errorMessage != null) ...[
            Text(
              state.errorMessage!,
              style: const TextStyle(color: HolidayColors.muted, fontSize: 12),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: HolidayColors.redDark,
                ),
                onPressed: state.isLoading
                    ? null
                    : () => ref
                          .read(holidayViewModelProvider.notifier)
                          .getHolidays(),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry holidays'),
              ),
            ),
          ],
          SizedBox(
            height: widget.calendarHeight,
            child: SfCalendar(
              controller: _controller,
              view: CalendarView.month,
              dataSource: HolidayCalendarDataSource(state.holidays),
              initialSelectedDate: _selectedDate,
              showNavigationArrow: true,
              showDatePickerButton: true,
              headerHeight: 48,
              viewHeaderHeight: 36,
              cellBorderColor: Colors.transparent,
              todayHighlightColor: HolidayColors.red,
              backgroundColor: Colors.white,
              selectionDecoration: const BoxDecoration(),
              headerStyle: const CalendarHeaderStyle(
                backgroundColor: Colors.white,
                textStyle: TextStyle(
                  fontFamily: 'Inter',
                  color: HolidayColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              viewHeaderStyle: const ViewHeaderStyle(
                backgroundColor: Colors.white,
                dayTextStyle: TextStyle(
                  fontFamily: 'Inter',
                  color: HolidayColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              monthViewSettings: const MonthViewSettings(
                showTrailingAndLeadingDates: false,
                appointmentDisplayMode: MonthAppointmentDisplayMode.none,
              ),
              onSelectionChanged: (details) {
                if (details.date == null) return;
                if (DateUtils.isSameDay(details.date, _selectedDate)) return;
                setState(
                  () => _selectedDate = DateUtils.dateOnly(details.date!),
                );
              },
              onViewChanged: (details) {
                final middle =
                    details.visibleDates[details.visibleDates.length ~/ 2];
                if (_selectedDate.year == middle.year &&
                    _selectedDate.month == middle.month) {
                  return;
                }
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  final date = DateTime(middle.year, middle.month);
                  setState(() => _selectedDate = date);
                  _controller.selectedDate = date;
                });
              },
              monthCellBuilder: (context, details) {
                final middle =
                    details.visibleDates[details.visibleDates.length ~/ 2];
                if (details.date.month != middle.month ||
                    details.date.year != middle.year) {
                  return const SizedBox.shrink();
                }
                return _DayCell(
                  date: details.date,
                  isHoliday: state.holidays.any(
                    (holiday) => _includesDate(holiday, details.date),
                  ),
                  isSelected: DateUtils.isSameDay(details.date, _selectedDate),
                  isCurrentMonth: details.date.month == middle.month,
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 6, color: HolidayColors.red),
                  SizedBox(width: 6),
                  Text(
                    'Holiday',
                    style: TextStyle(color: HolidayColors.muted, fontSize: 11),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle_outlined,
                    size: 10,
                    color: HolidayColors.muted,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Today',
                    style: TextStyle(color: HolidayColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(height: 1, color: HolidayColors.border),
          ),
          Text(
            DateFormat('EEEE, d MMMM').format(_selectedDate),
            style: const TextStyle(
              color: HolidayColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (selectedHolidays.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                state.isLoading
                    ? 'Loading holidays...'
                    : state.errorMessage != null
                    ? 'Holiday details are unavailable.'
                    : state.holidays.isEmpty
                    ? 'No holidays have been announced yet.'
                    : 'No holidays on this date.',
                style: const TextStyle(
                  color: HolidayColors.muted,
                  fontSize: 12,
                ),
              ),
            )
          else
            ...selectedHolidays.map(
              (holiday) => _HolidayCard(holiday: holiday),
            ),
        ],
      ),
    );
  }
}

bool _includesDate(HolidayEntity holiday, DateTime date) {
  final day = DateUtils.dateOnly(date);
  return !day.isBefore(DateUtils.dateOnly(holiday.holidayStartDate)) &&
      !day.isAfter(DateUtils.dateOnly(holiday.holidayEndDate));
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isHoliday,
    required this.isSelected,
    required this.isCurrentMonth,
  });
  final DateTime date;
  final bool isHoliday;
  final bool isSelected;
  final bool isCurrentMonth;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(date, DateTime.now());
    return Semantics(
      label:
          '${DateFormat.yMMMMd().format(date)}${isHoliday ? ', holiday' : ''}${today ? ', today' : ''}',
      selected: isSelected,
      excludeSemantics: true,
      child: Center(
        child: Container(
          width: 32,
          height: 36,
          decoration: BoxDecoration(
            color: isSelected
                ? HolidayColors.red
                : isHoliday
                ? HolidayColors.redLight
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            border: today
                ? Border.all(
                    color: isSelected
                        ? HolidayColors.redDark
                        : HolidayColors.muted,
                  )
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : isHoliday
                        ? HolidayColors.redDark
                        : isCurrentMonth
                        ? HolidayColors.ink
                        : const Color(0xFFB6BDC7),
                    fontSize: 12,
                    fontWeight: isHoliday || isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !isHoliday
                        ? Colors.transparent
                        : isSelected
                        ? Colors.white
                        : HolidayColors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HolidayCard extends StatelessWidget {
  const _HolidayCard({required this.holiday});
  final HolidayEntity holiday;

  @override
  Widget build(BuildContext context) {
    final start = DateFormat('d MMM').format(holiday.holidayStartDate);
    final end = DateFormat('d MMM y').format(holiday.holidayEndDate);
    final date =
        DateUtils.isSameDay(holiday.holidayStartDate, holiday.holidayEndDate)
        ? DateFormat('d MMM y').format(holiday.holidayStartDate)
        : '$start – $end';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HolidayColors.redLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 34,
            decoration: BoxDecoration(
              color: HolidayColors.red,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holiday.holidayName,
                  style: const TextStyle(
                    color: HolidayColors.redDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$date · All day',
                  style: const TextStyle(
                    color: HolidayColors.redDark,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
