import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/empty_widget.dart';
import 'package:attendance_flutter/core/common/styled_request_ui.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_calendar_data_source.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class HolidaySection extends ConsumerStatefulWidget {
  const HolidaySection({
    super.key,
    this.showHeader = true,
    this.calendarHeight = 342,
  });

  final bool showHeader;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader) const AppSectionTitle('Holidays'),
        if (state.isLoading) ...[
          const LinearProgressIndicator(
            backgroundColor: AppColors.fill,
            minHeight: 2,
          ),
          const SizedBox(height: 12),
        ],
        if (state.errorMessage != null && state.holidays.isNotEmpty) ...[
          Text(state.errorMessage!, style: AppText.caption),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: state.isLoading
                  ? null
                  : () => ref
                        .read(holidayViewModelProvider.notifier)
                        .getHolidays(),
              icon: const Icon(LucideIcons.refreshCw, size: 16),
              label: const Text('Retry holidays'),
            ),
          ),
        ],
        AppCard(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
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
              todayHighlightColor: AppColors.accent,
              backgroundColor: Colors.white,
              selectionDecoration: const BoxDecoration(),
              headerStyle: const CalendarHeaderStyle(
                backgroundColor: Colors.white,
                textStyle: AppText.heading,
              ),
              viewHeaderStyle: const ViewHeaderStyle(
                backgroundColor: Colors.white,
                dayTextStyle: AppText.caption,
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
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        AppSectionTitle(DateFormat('EEEE, d MMMM').format(_selectedDate)),
        if (state.holidays.isEmpty && !state.isLoading)
          EmptyWidget(
            message: state.errorMessage == null
                ? 'No holidays have been announced yet.'
                : 'Unable to load holidays',
            description: state.errorMessage,
            onRetry: () =>
                ref.read(holidayViewModelProvider.notifier).getHolidays(),
          )
        else if (selectedHolidays.isEmpty)
          Text(
            state.isLoading
                ? 'Loading holidays...'
                : 'No holidays on this date.',
            style: AppText.caption,
          )
        else
          AppListGroup(
            children: [
              for (final holiday in selectedHolidays)
                _HolidayRow(holiday: holiday),
            ],
          ),
      ],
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
  });
  final DateTime date;
  final bool isHoliday;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(date, DateTime.now());
    return Semantics(
      label:
          '${DateFormat.yMMMMd().format(date)}${isHoliday ? ', holiday' : ''}${today ? ', today' : ''}',
      selected: isSelected,
      excludeSemantics: true,
      child: Center(
        child: SizedBox(
          width: 36,
          height: 42,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppColors.accent : null,
                    border: today && !isSelected
                        ? Border.all(color: AppColors.accent)
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${date.day}',
                      style: AppText.body.copyWith(
                        fontSize: 13,
                        height: 1,
                        fontWeight: isHoliday || isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected
                            ? Colors.white
                            : isHoliday
                            ? HolidayColors.red
                            : AppColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isHoliday ? HolidayColors.red : null,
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

class _HolidayRow extends StatelessWidget {
  const _HolidayRow({required this.holiday});
  final HolidayEntity holiday;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(holiday.holidayName, style: AppText.label),
        const SizedBox(height: 2),
        Text(
          leaveDatesLabel(holiday.holidayStartDate, holiday.holidayEndDate),
          style: AppText.caption,
        ),
      ],
    ),
  );
}
