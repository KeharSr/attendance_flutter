import 'package:material_ui/material_ui.dart';
import 'package:attendance_flutter/core/common/compact_request_card.dart';
import 'package:attendance_flutter/core/common/styled_request_ui.dart';
import 'package:attendance_flutter/features/leave/domain/entity/leave_entity.dart';

class LeaveHistoryCardWidget extends StatelessWidget {
  const LeaveHistoryCardWidget({
    required this.request,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.actionsEnabled = true,
    super.key,
  });
  final LeaveEntity request;
  final VoidCallback? onView, onEdit, onDelete;
  final bool actionsEnabled;
  @override
  Widget build(BuildContext context) {
    return CompactRequestCard(
      title: leaveDatesLabel(request.startDate, request.endDate),
      reason: request.reason,
      status: request.status,
      onView: onView,
      onEdit: onEdit,
      onDelete: onDelete,
      actionsEnabled: actionsEnabled,
      details: [
        CompactRequestInfo(leaveDaysLabel(request.startDate, request.endDate)),
      ],
    );
  }
}
