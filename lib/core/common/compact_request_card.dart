import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_card.dart';
import 'app_theme.dart';

class RequestStatusPill extends StatelessWidget {
  const RequestStatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();
    final (background, foreground) = switch (normalized) {
      'pending' => (AppColors.warningLight, AppColors.warning),
      'approved' => (AppColors.successLight, AppColors.success),
      'rejected' => (AppColors.dangerLight, AppColors.danger),
      _ => (AppColors.fill, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        normalized.isEmpty
            ? 'Unknown'
            : '${normalized[0].toUpperCase()}${normalized.substring(1)}',
        style: AppText.label.copyWith(color: foreground, fontSize: 12),
      ),
    );
  }
}

class CompactRequestCard extends StatelessWidget {
  const CompactRequestCard({
    required this.title,
    required this.reason,
    required this.status,
    required this.details,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.actionsEnabled = true,
    super.key,
  });
  final String title, reason, status;
  final List<Widget> details;
  final VoidCallback? onView, onEdit, onDelete;
  final bool actionsEnabled;

  @override
  Widget build(BuildContext context) {
    final canAct =
        status.trim().toLowerCase() == 'pending' &&
        (onEdit != null || onDelete != null);
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    final heading = Text(
      title,
      style: AppText.label.copyWith(fontWeight: FontWeight.w600),
    );
    return AppCard(
      onTap: onView,
      padding: EdgeInsets.fromLTRB(16, 14, canAct ? 6 : 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: canAct ? 10 : 0),
            child: largeText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      const SizedBox(height: 6),
                      RequestStatusPill(status),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: 12),
                      RequestStatusPill(status),
                    ],
                  ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 12, runSpacing: 4, children: details),
                    const SizedBox(height: 4),
                    Text(
                      reason.trim().isEmpty ? 'No reason provided' : reason,
                      maxLines: largeText ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              if (canAct) ...[
                const SizedBox(width: 4),
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Edit request',
                    onPressed: actionsEnabled ? onEdit : null,
                    icon: const Icon(LucideIcons.pencil, size: 18),
                    color: AppColors.muted,
                  ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Delete request',
                    onPressed: actionsEnabled ? onDelete : null,
                    icon: const Icon(LucideIcons.trash2, size: 18),
                    color: AppColors.muted,
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// One fact on a request card, optionally introduced by a short label.
class CompactRequestInfo extends StatelessWidget {
  const CompactRequestInfo(
    this.value, {
    this.label,
    this.color = AppColors.ink,
    this.semanticLabel,
    super.key,
  });
  final String value;
  final String? label;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: AppText.caption),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(value, style: AppText.caption.copyWith(color: color)),
        ),
      ],
    ),
  );
}
