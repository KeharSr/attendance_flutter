import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_theme.dart';
import 'app_loading_indicator.dart';

/// Borders, fill and padding come from the app's input theme.
InputDecoration cleanRequestInput(String hint, {IconData? icon}) =>
    InputDecoration(
      hintText: hint,
      suffixIcon: icon == null
          ? null
          : Icon(icon, size: 18, color: AppColors.muted),
      errorMaxLines: 3,
    );

class RequestFieldLabel extends StatelessWidget {
  const RequestFieldLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(label, style: AppText.label.copyWith(fontSize: 13)),
  );
}

class RequestFieldPair extends StatelessWidget {
  const RequestFieldPair({
    required this.first,
    required this.second,
    super.key,
  });
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 300 ||
          MediaQuery.textScalerOf(context).scale(13) > 18) {
        return Column(children: [first, const SizedBox(height: 16), second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}

class RequestReasonField extends StatelessWidget {
  const RequestReasonField({
    required this.controller,
    required this.enabled,
    this.hint = 'Briefly explain your request',
    super.key,
  });
  final TextEditingController controller;
  final bool enabled;
  final String hint;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const RequestFieldLabel('Reason'),
      TextFormField(
        controller: controller,
        enabled: enabled,
        minLines: 4,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: cleanRequestInput(hint),
        style: AppText.body,
        validator: (value) {
          final length = value?.trim().length ?? 0;
          if (length == 0) return 'Please add a reason.';
          return length < 5 ? 'Please provide a little more detail.' : null;
        },
      ),
    ],
  );
}

class CleanRequestForm extends StatelessWidget {
  const CleanRequestForm({
    required this.formKey,
    required this.fields,
    required this.loading,
    required this.onSubmit,
    this.title,
    this.editing = false,
    this.errorMessage,
    super.key,
  });

  /// Omitted when the page's top bar already names the form.
  final String? title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final bool loading, editing;
  final VoidCallback onSubmit;
  final String? errorMessage;
  @override
  Widget build(BuildContext context) => ListView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
    children: [
      if (title != null) ...[
        Text(title!, style: AppText.title),
        const SizedBox(height: 20),
      ],
      Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...fields,
            if (errorMessage != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  errorMessage!,
                  style: AppText.caption.copyWith(color: AppColors.danger),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: loading ? null : onSubmit,
              child: loading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLoadingIndicator(size: 16, strokeWidth: 2),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(editing ? 'Saving...' : 'Submitting...'),
                        ),
                      ],
                    )
                  : Text(editing ? 'Save changes' : 'Submit request'),
            ),
          ],
        ),
      ),
    ],
  );
}

class RequestTimeField extends StatelessWidget {
  const RequestTimeField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.clearable = false,
    this.initialTime = const TimeOfDay(hour: 9, minute: 0),
    super.key,
  });
  final String label;
  final TimeOfDay? value;
  final bool enabled, clearable;
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay?> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RequestFieldLabel(label),
      TextFormField(
        key: ValueKey('$label-${value?.hour}:${value?.minute}'),
        readOnly: true,
        enabled: enabled,
        initialValue: value?.format(context),
        style: AppText.body,
        decoration: cleanRequestInput('Select time', icon: LucideIcons.clock)
            .copyWith(
              suffixIcon: clearable && value != null
                  ? IconButton(
                      tooltip: 'Clear $label',
                      onPressed: enabled ? () => onChanged(null) : null,
                      icon: const Icon(LucideIcons.x, size: 18),
                    )
                  : null,
            ),
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: value ?? initialTime,
            switchToInputEntryModeIcon: const Icon(LucideIcons.keyboard),
            switchToTimerEntryModeIcon: const Icon(LucideIcons.clock),
          );
          if (time != null && context.mounted) onChanged(time);
        },
      ),
    ],
  );
}
