import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/attendance_history_view.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/profile_view.dart';
import 'package:attendance_flutter/features/holiday/presentation/view/holiday_view.dart';
import 'package:attendance_flutter/features/shifts/presentation/view/shifts_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    Widget link(IconData icon, String title, Widget destination) => AppListRow(
      icon: icon,
      title: title,
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => destination)),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppListGroup(
            children: [
              link(
                LucideIcons.history,
                'Attendance history',
                const AttendanceHistoryView(),
              ),
              link(LucideIcons.calendarClock, 'My shift', const ShiftsView()),
              link(LucideIcons.calendarDays, 'Holidays', const HolidayView()),
              link(LucideIcons.user, 'Profile', const ProfilePage()),
            ],
          ),
        ),
      ),
    );
  }
}
