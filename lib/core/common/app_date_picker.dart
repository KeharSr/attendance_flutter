import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  DateTime? selectedDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String helpText = 'Select date',
}) {
  final today = DateUtils.dateOnly(DateTime.now());
  final minimumDate = DateUtils.dateOnly(
    firstDate ?? today.subtract(const Duration(days: 3)),
  );
  final maximumDate = DateUtils.dateOnly(
    lastDate ?? DateTime(today.year + 2, today.month, today.day),
  );
  final requestedDate = DateUtils.dateOnly(selectedDate ?? minimumDate);
  final initialDate = requestedDate.isBefore(minimumDate)
      ? minimumDate
      : requestedDate.isAfter(maximumDate)
      ? maximumDate
      : requestedDate;

  return showDatePicker(
    context: context,
    switchToInputEntryModeIcon: const Icon(LucideIcons.pencil),
    switchToCalendarEntryModeIcon: const Icon(LucideIcons.calendar),
    initialDate: initialDate,
    firstDate: minimumDate,
    lastDate: maximumDate,
    helpText: helpText,
    cancelText: 'Cancel',
    confirmText: 'Select',
    fieldHintText: 'MM/DD/YYYY',
  );
}
