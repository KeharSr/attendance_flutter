import 'package:attendance_flutter/core/common/clean_request_detail.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:attendance_flutter/features/overtime/domain/entity/overtime_entity.dart';

import '../widgets/overtime_ui.dart';

class OvertimeDetailView extends StatelessWidget {
  const OvertimeDetailView({
    required this.requestId,
    required this.requests,
    super.key,
  });
  final String requestId;
  final List<OvertimeEntity> requests;

  String? _timestamp(String? value) {
    final date = DateTime.tryParse(value ?? '');
    return date == null
        ? null
        : DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    OvertimeEntity? report;
    for (final request in requests) {
      if (request.id == requestId) {
        report = request;
        break;
      }
    }
    final request = report;
    final status = request?.status.trim().toLowerCase() ?? '';
    final hasApproval =
        status == 'approved' ||
        request?.overtimeAcceptedHours != null ||
        request?.overtimeApproveStartTime?.trim().isNotEmpty == true ||
        request?.overtimeApproveEndTime?.trim().isNotEmpty == true;
    final created = _timestamp(request?.createdAt);
    final updated = _timestamp(request?.updatedAt);

    return CleanRequestDetail(
      title: 'Overtime details',
      found: request != null,
      dateLabel: 'Work date',
      dateValue: request == null ? '' : overtimeDate(request.workDate),
      status: status,
      reason: request?.reason ?? '',
      fields: [
        RequestDetailRow(
          label: 'Requested Time',
          value: overtimeRange(
            request?.overtimeStartTime,
            request?.overtimeEndTime,
          ),
        ),
        RequestDetailRow(
          label: 'Requested Hours',
          value: overtimeHours(
            request?.overtimeStartTime,
            request?.overtimeEndTime,
            hours: request?.overtimeRequestedHours,
          ),
          emphasis: true,
        ),
      ],
      decisionFields: [
        if (hasApproval) ...[
          RequestDetailRow(
            label: 'Approved Time',
            value: overtimeRange(
              request?.overtimeApproveStartTime,
              request?.overtimeApproveEndTime,
            ),
          ),
          RequestDetailRow(
            label: 'Accepted Hours',
            value: overtimeHours(
              request?.overtimeApproveStartTime,
              request?.overtimeApproveEndTime,
              hours: request?.overtimeAcceptedHours,
            ),
            emphasis: true,
            color: status == 'approved' ? AppColors.success : AppColors.ink,
          ),
        ],
      ],
      adminNote: RequestDetailNote(
        label: 'Admin Comment',
        value: request?.adminComment?.trim().isNotEmpty == true
            ? request!.adminComment!
            : 'No comment provided.',
      ),
      footer: [
        if (created != null) 'Created $created',
        if (updated != null) 'Updated $updated',
      ],
    );
  }
}
