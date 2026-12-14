import 'package:attendance_flutter/core/domain/entity/request_summary_entity.dart';
import 'package:material_ui/material_ui.dart';

import 'app_card.dart';
import 'app_theme.dart';

class RequestSummary extends StatelessWidget {
  const RequestSummary({
    this.summary,
    this.loading = false,
    this.unavailable = false,
    super.key,
  });

  final RequestSummaryEntity? summary;
  final bool loading;
  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    String value(num? total) =>
        loading || unavailable || total == null ? '—' : '$total';

    final metrics = [
      ('Total applied', value(summary?.totalApplied)),
      ('Approved', value(summary?.totalApproved)),
      ('Pending', value(summary?.totalPending)),
      ('Rejected', value(summary?.totalRejected)),
    ];

    Widget metric((String, String) item) => Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.$2, style: AppText.title),
          const SizedBox(height: 2),
          Text(item.$1, style: AppText.caption.copyWith(fontSize: 12)),
        ],
      ),
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          if (constraints.maxWidth >= 300 &&
              MediaQuery.textScalerOf(context).scale(12) <= 14) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, item) in metrics.indexed) ...[
                  if (index > 0) const SizedBox(width: gap),
                  // The first label is the longest, so it gets more room.
                  Expanded(flex: index == 0 ? 13 : 10, child: metric(item)),
                ],
              ],
            );
          }
          return Wrap(
            spacing: gap,
            runSpacing: 12,
            children: [
              for (final item in metrics)
                SizedBox(
                  width: (constraints.maxWidth - gap) / 2,
                  child: metric(item),
                ),
            ],
          );
        },
      ),
    );
  }
}
