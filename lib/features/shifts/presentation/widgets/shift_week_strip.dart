import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Sunday to Saturday, with the working days filled in.
class ShiftWeekStrip extends StatelessWidget {
  const ShiftWeekStrip({
    required this.weekdays,
    this.today,
    this.muted = false,
    super.key,
  });

  final Set<int> weekdays;

  /// Weekday to underline, if any.
  final int? today;
  final bool muted;

  static const _days = [
    (DateTime.sunday, 'Sun', 'Sunday'),
    (DateTime.monday, 'Mon', 'Monday'),
    (DateTime.tuesday, 'Tue', 'Tuesday'),
    (DateTime.wednesday, 'Wed', 'Wednesday'),
    (DateTime.thursday, 'Thu', 'Thursday'),
    (DateTime.friday, 'Fri', 'Friday'),
    (DateTime.saturday, 'Sat', 'Saturday'),
  ];

  @override
  Widget build(BuildContext context) {
    final names = [
      for (final (day, _, name) in _days)
        if (weekdays.contains(day)) name,
    ];
    return Semantics(
      label: 'Working days: ${names.join(', ')}',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (index, (day, short, _)) in _days.indexed) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(child: _day(short, weekdays.contains(day), day == today)),
          ],
        ],
      ),
    );
  }

  Widget _day(String label, bool works, bool isToday) => Column(
    children: [
      Container(
        height: 38,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          borderRadius: AppRadius.control,
          color: !works
              ? AppColors.fill
              : muted
              ? AppColors.accentLight
              : AppColors.accent,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: AppText.caption.copyWith(
              fontWeight: works ? FontWeight.w600 : FontWeight.w400,
              color: !works
                  ? AppColors.muted
                  : muted
                  ? AppColors.accent
                  : Colors.white,
            ),
          ),
        ),
      ),
      if (today != null) ...[
        const SizedBox(height: 5),
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: AppRadius.control,
            color: isToday ? AppColors.accent : null,
          ),
        ),
      ],
    ],
  );
}
