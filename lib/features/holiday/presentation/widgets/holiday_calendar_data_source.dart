import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_colors.dart';
import 'package:attendance_flutter/features/holiday/domain/entity/holiday_entity.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class HolidayCalendarDataSource extends CalendarDataSource {
  HolidayCalendarDataSource(List<HolidayEntity> holidays) {
    appointments = holidays.map((holiday) {
      final start = holiday.holidayStartDate;
      final end = holiday.holidayEndDate;
      return Appointment(
        id: holiday.id,
        subject: holiday.holidayName,
        startTime: DateTime(start.year, start.month, start.day),
        // Backend end dates are inclusive; stop before the following midnight.
        endTime: DateTime(end.year, end.month, end.day, 23, 59, 59),
        isAllDay: true,
        color: HolidayColors.red,
      );
    }).toList();
  }
}
