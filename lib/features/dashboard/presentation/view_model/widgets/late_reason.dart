import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_loading_indicator.dart';
import 'package:attendance_flutter/core/common/app_snackbar.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/request_form_ui.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "25 min" or "1h 10m".
String lateDurationLabel(int minutes) =>
    minutes < 60 ? '$minutes min' : '${minutes ~/ 60}h ${minutes % 60}m';

/// Reminds the user that today's late reason is still missing.
class LateReasonCard extends StatelessWidget {
  const LateReasonCard({
    required this.lateMinutes,
    this.initialReason = '',
    super.key,
  });
  final int lateMinutes;
  final String initialReason;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              LucideIcons.clockAlert,
              size: 20,
              color: AppColors.warning,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'You were ${lateDurationLabel(lateMinutes)} late today',
                style: AppText.heading,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Add a reason before the end of the day.',
          style: AppText.caption,
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => showLateReasonDialog(
            context,
            lateMinutes,
            initialReason: initialReason,
          ),
          child: const Text('Add reason'),
        ),
      ],
    ),
  );
}

/// Asks for the reason before a late clock-in. Null means the user cancelled,
/// so they must not be clocked in.
Future<String?> askLateReason(
  BuildContext context,
  int lateMinutes, {
  String initialReason = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _LateReasonDialog(
    lateMinutes: lateMinutes,
    initialReason: initialReason,
    beforeClockIn: true,
  ),
);

/// Sends the reason for a clock-in that already happened.
Future<void> showLateReasonDialog(
  BuildContext context,
  int lateMinutes, {
  String initialReason = '',
}) async {
  final saved = await showDialog<String>(
    context: context,
    builder: (_) => _LateReasonDialog(
      lateMinutes: lateMinutes,
      initialReason: initialReason,
      beforeClockIn: false,
    ),
  );
  if (saved != null && context.mounted) {
    AppSnackBar.success(context, 'Late reason saved.');
  }
}

class _LateReasonDialog extends ConsumerStatefulWidget {
  const _LateReasonDialog({
    required this.lateMinutes,
    required this.initialReason,
    required this.beforeClockIn,
  });
  final int lateMinutes;
  final String initialReason;
  final bool beforeClockIn;

  @override
  ConsumerState<_LateReasonDialog> createState() => _LateReasonDialogState();
}

class _LateReasonDialogState extends ConsumerState<_LateReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _reason = TextEditingController(text: widget.initialReason);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final reason = _reason.text.trim();
    if (widget.beforeClockIn) {
      Navigator.pop(context, reason);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await ref
        .read(attendanceViewModelProvider.notifier)
        .submitLateReason(reason);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, reason);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: Text(
        '${widget.beforeClockIn ? 'You are' : 'You were'} '
        '${lateDurationLabel(widget.lateMinutes)} late',
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.beforeClockIn
                    ? "Add a reason to clock in. You can't change it later."
                    : "You can't change the reason after you send it.",
              ),
              const SizedBox(height: 16),
              RequestReasonField(
                controller: _reason,
                enabled: !_saving,
                hint: widget.beforeClockIn
                    ? 'Why are you late?'
                    : 'Why were you late?',
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: AppText.caption.copyWith(color: AppColors.danger),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(widget.beforeClockIn ? 'Cancel' : 'Later'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const AppLoadingIndicator(
                  size: 18,
                  strokeWidth: 2,
                  label: 'Sending reason',
                )
              : Text(widget.beforeClockIn ? 'Clock in' : 'Send reason'),
        ),
      ],
    ),
  );
}
