import 'package:material_ui/material_ui.dart';
import 'package:attendance_flutter/core/common/compact_request_card.dart';
import 'package:attendance_flutter/core/common/styled_request_ui.dart';
import 'package:attendance_flutter/core/common/request_detail_ui.dart';
import 'package:attendance_flutter/features/missing_attendance/domain/entity/missing_attendance_entity.dart';

class MissingAttendanceHistoryCardWidget extends StatelessWidget {
  const MissingAttendanceHistoryCardWidget({
    required this.request,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.actionsEnabled = true,
    super.key,
  });
  final MissingAttendanceEntity request;
  final VoidCallback? onView, onEdit, onDelete;
  final bool actionsEnabled;
  @override
  Widget build(BuildContext context) {
    return CompactRequestCard(
      title: styledRequestDate(request.missingDate),
      reason: request.reason,
      status: request.status,
      onView: onView,
      onEdit: onEdit,
      onDelete: onDelete,
      actionsEnabled: actionsEnabled,
      details: [
        CompactRequestInfo(
          requestDisplayTime(request.requestedCheckIn),
          label: 'In',
          semanticLabel: 'Requested check-in',
        ),
        CompactRequestInfo(
          requestDisplayTime(request.requestCheckOut),
          label: 'Out',
          semanticLabel: 'Requested check-out',
        ),
      ],
    );
  }
}
