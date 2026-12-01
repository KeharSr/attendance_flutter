import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/attendance_history_view.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/profile_view.dart';
import 'package:attendance_flutter/features/holiday/presentation/view/holiday_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SettingsTile(
                  icon: LucideIcons.history,
                  title: 'Attendance history',
                  destination: AttendanceHistoryView(),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SettingsTile(
                  icon: LucideIcons.calendarDays,
                  title: 'Holidays',
                  destination: HolidayView(),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SettingsTile(
                  icon: LucideIcons.user,
                  title: 'Profile',
                  destination: ProfilePage(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.destination,
  });

  final IconData icon;
  final String title;
  final Widget destination;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFFEAECF0), width: .6),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => destination)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF344054), size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 11,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
