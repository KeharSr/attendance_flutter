import 'package:material_ui/material_ui.dart';

import 'app_card.dart';
import 'app_theme.dart';
import 'app_top_bar.dart';
import 'compact_request_card.dart';
import 'empty_widget.dart';

class CleanRequestDetail extends StatelessWidget {
  const CleanRequestDetail({
    required this.title,
    required this.dateLabel,
    required this.dateValue,
    required this.status,
    required this.reason,
    required this.fields,
    this.decisionFields = const [],
    this.adminNote,
    this.footer = const [],
    this.found = true,
    super.key,
  });
  final String title, dateLabel, dateValue, status, reason;
  final List<Widget> fields;

  /// Extra rows describing what the administrator approved.
  final List<Widget> decisionFields;

  /// The administrator's comment or rejection reason.
  final RequestDetailNote? adminNote;

  /// Quiet lines under the cards, such as timestamps.
  final List<String> footer;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();
    final decision = switch (normalized) {
      'approved' => 'Your request has been approved.',
      'rejected' => 'Your request has been rejected.',
      'pending' => 'Awaiting administrator review.',
      'cancelled' || 'canceled' => 'This request has been cancelled.',
      _ => 'No administrator decision is available.',
    };
    final closed =
        normalized == 'rejected' ||
        normalized == 'cancelled' ||
        normalized == 'canceled';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(title: title, automaticallyImplyLeading: true),
      body: !found
          ? const EmptyWidget(message: 'Request not found.')
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(dateLabel, style: AppText.caption),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(dateValue, style: AppText.title),
                            RequestStatusPill(status),
                          ],
                        ),
                        const SizedBox(height: 20),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Employee Request',
                                style: AppText.heading,
                              ),
                              const SizedBox(height: 8),
                              ...fields,
                              const SizedBox(height: 8),
                              RequestDetailNote(
                                label: 'Reason',
                                value: reason.trim().isEmpty
                                    ? 'No reason provided'
                                    : reason,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                closed
                                    ? 'Administrator Decision'
                                    : 'Administrator Approval',
                                style: AppText.heading,
                              ),
                              const SizedBox(height: 6),
                              Text(decision, style: AppText.caption),
                              if (decisionFields.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                ...decisionFields,
                              ],
                              if (adminNote != null) ...[
                                const SizedBox(height: 12),
                                adminNote!,
                              ],
                            ],
                          ),
                        ),
                        if (footer.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          for (final line in footer)
                            Text(
                              line,
                              style: AppText.caption.copyWith(fontSize: 12),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class RequestDetailRow extends StatelessWidget {
  const RequestDetailRow({
    required this.label,
    required this.value,
    this.emphasis = false,
    this.color = AppColors.ink,
    super.key,
  });
  final String label, value;
  final bool emphasis;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final labelText = Text(label, style: AppText.caption);
        final valueStyle = AppText.body.copyWith(
          color: color,
          fontWeight: emphasis ? FontWeight.w600 : FontWeight.w400,
        );
        if (constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(13) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelText,
              const SizedBox(height: 2),
              Text(value, style: valueStyle),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 4, child: labelText),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: Text(value, textAlign: TextAlign.end, style: valueStyle),
            ),
          ],
        );
      },
    ),
  );
}

class RequestDetailNote extends StatelessWidget {
  const RequestDetailNote({
    required this.label,
    required this.value,
    super.key,
  });
  final String label, value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.caption),
      const SizedBox(height: 4),
      Text(value, style: AppText.body),
    ],
  );
}
