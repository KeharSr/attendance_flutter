import 'package:attendance_flutter/core/domain/entity/request_summary_entity.dart';
import 'package:attendance_flutter/core/common/request_summary.dart';
import 'package:attendance_flutter/core/common/request_ui.dart';
import 'package:attendance_flutter/features/leave/domain/entity/leave_entity.dart';
import 'package:attendance_flutter/features/leave/presentation/widgets/leave_history_card_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'leave_detail_view.dart';

class LeaveHistoryView extends StatelessWidget {
  const LeaveHistoryView({
    super.key,
    required this.requests,
    required this.isLoading,
    this.errorMessage,
    this.onRefresh,
    this.onEdit,
    this.onDelete,
    this.filters,
    this.summary,
  });
  final List<LeaveEntity> requests;
  final Widget? filters;
  final RequestSummaryEntity? summary;
  final ValueChanged<LeaveEntity>? onEdit;
  final ValueChanged<LeaveEntity>? onDelete;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function()? onRefresh;
  @override
  Widget build(BuildContext context) => RequestHistoryList(
    summary: Column(
      children: [
        ?filters,
        RequestSummary(
          summary: summary,
          loading: isLoading,
          unavailable: errorMessage != null,
        ),
      ],
    ),
    count: requests.length,
    loading: isLoading,
    error: errorMessage,
    onRefresh: onRefresh,
    emptyText: 'No leave requests found',
    itemBuilder: (context, index) => LeaveHistoryCardWidget(
      request: requests[index],
      actionsEnabled: !isLoading,
      onEdit: onEdit == null ? null : () => onEdit!(requests[index]),
      onDelete: onDelete == null ? null : () => onDelete!(requests[index]),
      onView: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LeaveDetailView(
            requestId: requests[index].id,
            requests: requests,
          ),
        ),
      ),
    ),
  );
}
