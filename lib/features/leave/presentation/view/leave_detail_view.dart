import 'package:material_ui/material_ui.dart';
import 'package:attendance_flutter/core/common/clean_request_detail.dart';
import 'package:attendance_flutter/core/common/styled_request_ui.dart';

import 'package:attendance_flutter/features/leave/domain/entity/leave_entity.dart';

class LeaveDetailView extends StatelessWidget {
  const LeaveDetailView({
    required this.requestId,
    required this.requests,
    super.key,
  });
  final String requestId;
  final List<LeaveEntity> requests;
  @override
  Widget build(BuildContext context) {
    LeaveEntity? report;
    for (final request in requests) {
      if (request.id == requestId) {
        report = request;
        break;
      }
    }

    return CleanRequestDetail(
      title: 'Leave details',
      found: report != null,
      dateLabel: 'Leave dates',
      dateValue: report == null
          ? ''
          : leaveDatesLabel(report.startDate, report.endDate),
      status: report?.status ?? '',
      reason: report?.reason ?? '',
      adminNote: _rejectionNote(report),
      fields: report == null
          ? []
          : [
              RequestDetailRow(
                label: 'Start date',
                value: styledRequestDate(report.startDate.toIso8601String()),
              ),
              RequestDetailRow(
                label: 'End date',
                value: styledRequestDate(report.endDate.toIso8601String()),
              ),
              RequestDetailRow(
                label: 'Requested Days',
                value: leaveDaysLabel(report.startDate, report.endDate),
                emphasis: true,
              ),
            ],
    );
  }
}

RequestDetailNote? _rejectionNote(LeaveEntity? report) {
  if (report?.status.trim().toLowerCase() != 'rejected') return null;
  final reason = report?.rejectionReason?.trim() ?? '';
  return RequestDetailNote(
    label: 'Rejection reason',
    value: reason.isEmpty ? 'No rejection reason provided.' : reason,
  );
}
