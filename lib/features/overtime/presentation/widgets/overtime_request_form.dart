import 'package:attendance_flutter/core/common/request_form_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_date_picker.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';

class OvertimeRequestForm extends StatelessWidget {
  const OvertimeRequestForm({
    required this.workDate,
    required this.onDateChanged,
    required this.isLoading,
    this.editing = false,
    this.firstDate,
    this.lastDate,
    super.key,
    required this.formKey,
    required this.startTimeController,
    required this.endTimeController,
    required this.reasonController,
    required this.onSubmit,
  });

  final DateTime? workDate;
  final ValueChanged<DateTime> onDateChanged;
  final bool isLoading, editing;
  final DateTime? firstDate, lastDate;
  final GlobalKey<FormState> formKey;
  final TextEditingController startTimeController;
  final TextEditingController endTimeController;
  final TextEditingController reasonController;
  final VoidCallback onSubmit;

  Future<void> _pickTime(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final parts = controller.text.split(':');
    final initial = parts.length == 2
        ? TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]))
        : TimeOfDay.now();
    final selected = await showTimePicker(
      switchToInputEntryModeIcon: const Icon(LucideIcons.keyboard),
      switchToTimerEntryModeIcon: const Icon(LucideIcons.clock),
      context: context,
      initialTime: initial,
    );
    if (selected != null && context.mounted) {
      controller.text =
          '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget _timeField(BuildContext context, {required bool start}) {
    final controller = start ? startTimeController : endTimeController;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RequestFieldLabel(start ? 'Start time' : 'End time'),
        TextFormField(
          controller: controller,
          readOnly: true,
          enabled: !isLoading,
          style: AppText.body,
          decoration: cleanRequestInput('Select time', icon: LucideIcons.clock),
          onTap: () => _pickTime(context, controller),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return start
                  ? 'Select an overtime start time.'
                  : 'Select an overtime end time.';
            }
            if (!start &&
                startTimeController.text.isNotEmpty &&
                value.compareTo(startTimeController.text) <= 0) {
              return 'End time must be later than start time.';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => CleanRequestForm(
    title: editing ? null : 'Request overtime',
    formKey: formKey,
    loading: isLoading,
    editing: editing,
    onSubmit: onSubmit,
    fields: [
      const RequestFieldLabel('Work date'),
      TextFormField(
        key: ValueKey(workDate),
        readOnly: true,
        enabled: !isLoading,
        style: AppText.body,
        initialValue: workDate == null
            ? ''
            : DateTimeUtils.formatDate(workDate!),
        decoration: cleanRequestInput(
          'Select work date',
          icon: LucideIcons.calendar,
        ),
        validator: (_) => workDate == null ? 'Select a work date.' : null,
        onTap: () async {
          final date = await showAppDatePicker(
            context,
            selectedDate: workDate,
            firstDate: firstDate,
            lastDate: lastDate,
            helpText: 'Select work date',
          );
          if (date != null && context.mounted) onDateChanged(date);
        },
      ),
      const SizedBox(height: 20),
      RequestFieldPair(
        first: _timeField(context, start: true),
        second: _timeField(context, start: false),
      ),
      const SizedBox(height: 8),
      const Text(
        'Start and end times must be on the same day.',
        style: AppText.caption,
      ),
      const SizedBox(height: 20),
      RequestReasonField(
        controller: reasonController,
        enabled: !isLoading,
        hint: 'What did you work on?',
      ),
    ],
  );
}
