import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_top_bar.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:attendance_flutter/core/common/empty_widget.dart';
import 'package:attendance_flutter/core/error/failure.dart';

import '../view_model/state/attendance_history_record.dart';
import '../view_model/view_model/attendance_history_view_model.dart';
import '../view_model/widgets/late_reason.dart';

class AttendanceHistoryView extends ConsumerStatefulWidget {
  const AttendanceHistoryView({super.key});

  @override
  ConsumerState<AttendanceHistoryView> createState() =>
      _AttendanceHistoryViewState();
}

class _AttendanceHistoryViewState extends ConsumerState<AttendanceHistoryView> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  AttendanceHistoryStatus? _filter;
  bool _latestFirst = true;
  final _tableScroll = ScrollController();

  @override
  void dispose() {
    _tableScroll.dispose();
    super.dispose();
  }

  void _changeMonth(int offset) => setState(() {
    _month = DateTime(_month.year, _month.month + offset);
  });

  Future<void> _pickMonth() async {
    var year = _month.year;
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          title: const Text('Choose month'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous year',
                      onPressed: year > 1 ? () => update(() => year--) : null,
                      icon: const Icon(LucideIcons.chevronLeft),
                    ),
                    Expanded(child: Text('$year', textAlign: TextAlign.center)),
                    IconButton(
                      tooltip: 'Next year',
                      onPressed: year < _today.year
                          ? () => update(() => year++)
                          : null,
                      icon: const Icon(LucideIcons.chevronRight),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: List.generate(12, (index) {
                    final month = DateTime(year, index + 1);
                    final enabled = !month.isAfter(_today);
                    return SizedBox(
                      width: 76,
                      child: TextButton(
                        onPressed: enabled
                            ? () => Navigator.pop(context, month)
                            : null,
                        style: TextButton.styleFrom(
                          backgroundColor: month == _month
                              ? AppColors.accentLight
                              : null,
                        ),
                        child: Text(DateFormat.MMM().format(month)),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) setState(() => _month = selected);
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(attendanceHistoryProvider(_month));
    // Never show stale records under a new month or a failed refresh.
    final records = history.isLoading || history.hasError
        ? <AttendanceHistoryRecord>[]
        : (history.value ?? [])
              .map(
                (record) =>
                    AttendanceHistoryRecord(record, now: DateTime.now()),
              )
              .toList();
    records.sort(
      (a, b) =>
          AttendanceHistoryRecord.compare(a, b, latestFirst: _latestFirst),
    );
    final visible = records
        .where((day) => _filter == null || day.status == _filter)
        .toList();
    final currentMonth =
        _month.year == _today.year && _month.month == _today.month;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppTopBar(
        title: 'Attendance history',
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: RefreshIndicator(
              onRefresh: () async {
                final provider = attendanceHistoryProvider(_month);
                ref.invalidate(provider);
                try {
                  await ref.read(provider.future);
                } catch (_) {
                  // The provider exposes the failure through the retry UI.
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Previous month',
                            visualDensity: VisualDensity.compact,
                            onPressed: _month.year == 1 && _month.month == 1
                                ? null
                                : () => _changeMonth(-1),
                            icon: const Icon(LucideIcons.chevronLeft, size: 18),
                          ),
                          Flexible(
                            child: TextButton(
                              onPressed: _pickMonth,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                foregroundColor: AppColors.ink,
                                textStyle: AppText.label,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      DateFormat.yMMM().format(_month),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(LucideIcons.chevronDown, size: 14),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next month',
                            visualDensity: VisualDensity.compact,
                            onPressed: currentMonth
                                ? null
                                : () => _changeMonth(1),
                            icon: const Icon(
                              LucideIcons.chevronRight,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Filter by status',
                        initialValue: _filter?.name ?? 'all',
                        onSelected: (value) => setState(() {
                          _filter = value == 'all'
                              ? null
                              : AttendanceHistoryStatus.values.byName(value);
                        }),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'all',
                            child: Text('All statuses'),
                          ),
                          for (final status in AttendanceHistoryStatus.values)
                            PopupMenuItem(
                              value: status.name,
                              child: Text(status.label),
                            ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.listFilter,
                                size: 15,
                                color: AppColors.muted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _filter?.label ?? 'All',
                                style: AppText.label.copyWith(fontSize: 13),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                LucideIcons.chevronDown,
                                size: 12,
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        history.isLoading
                            ? 'Loading records…'
                            : history.hasError
                            ? 'Records unavailable'
                            : '${visible.length} ${visible.length == 1 ? 'record' : 'records'}',
                        style: AppText.caption,
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _latestFirst = !_latestFirst),
                        icon: const Icon(LucideIcons.arrowDownUp, size: 14),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.muted,
                          textStyle: AppText.caption,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          visualDensity: VisualDensity.compact,
                        ),
                        label: Text(
                          _latestFirst ? 'Latest first' : 'Oldest first',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (history.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (history.hasError)
                    AppCard(
                      child: EmptyWidget(
                        message: 'Unable to load attendance history',
                        description: history.error is Failure
                            ? (history.error as Failure).message
                            : 'Please try again.',
                        onRetry: () =>
                            ref.invalidate(attendanceHistoryProvider(_month)),
                      ),
                    )
                  else if (visible.isEmpty)
                    AppCard(
                      child: Column(
                        children: [
                          EmptyWidget(
                            message: 'No records found',
                            description:
                                'Try another month or attendance status.',
                            onRetry: () => ref.invalidate(
                              attendanceHistoryProvider(_month),
                            ),
                          ),
                          if (_filter != null)
                            TextButton(
                              onPressed: () => setState(() => _filter = null),
                              child: const Text('Clear filter'),
                            ),
                        ],
                      ),
                    ),
                  if (visible.isNotEmpty)
                    _AttendanceTable(
                      records: visible,
                      controller: _tableScroll,
                    ),
                  if (visible.any((day) => day.attendance.autoClockedOut))
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Auto: ',
                              style: AppText.caption.copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  "You didn't clock out, so your shift end "
                                  'time was used. Send a missing attendance '
                                  "request if it's wrong.",
                            ),
                          ],
                        ),
                        style: AppText.caption,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension _HistoryStatusStyle on AttendanceHistoryStatus {
  String get label => switch (this) {
    AttendanceHistoryStatus.present => 'Present',
    AttendanceHistoryStatus.inProgress => 'In progress',
    AttendanceHistoryStatus.missing => 'Missing entry',
  };

  Color get color => switch (this) {
    AttendanceHistoryStatus.present => AppColors.success,
    AttendanceHistoryStatus.inProgress => AppColors.accent,
    AttendanceHistoryStatus.missing => AppColors.warning,
  };
}

class _AttendanceTable extends StatelessWidget {
  const _AttendanceTable({required this.records, required this.controller});
  final List<AttendanceHistoryRecord> records;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context);
    final rowHeight = textScale.scale(14) * 2 + 20;
    return AppCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) => Scrollbar(
          controller: controller,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: controller,
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                horizontalMargin: 12,
                columnSpacing: 14,
                dividerThickness: 1,
                headingRowHeight: rowHeight,
                dataRowMinHeight: rowHeight,
                dataRowMaxHeight: rowHeight,
                headingTextStyle: AppText.caption.copyWith(fontSize: 12),
                dataTextStyle: AppText.body.copyWith(
                  fontSize: 12,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                columns: [
                  for (final label in [
                    'Date',
                    'Clock in',
                    'Clock out',
                    'Worked',
                    'Status',
                  ])
                    DataColumn(label: Text(label, softWrap: false)),
                ],
                rows: [
                  for (final day in records)
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            day.date == null
                                ? '\u2014'
                                : DateFormat('dd MMM').format(day.date!),
                            softWrap: false,
                          ),
                        ),
                        DataCell(
                          Text.rich(
                            TextSpan(
                              text: day.checkIn == null
                                  ? '\u2014'
                                  : DateTimeUtils.formatTime(day.checkIn!),
                              children: [
                                if (day.attendance.lateMinutes > 0)
                                  TextSpan(
                                    text:
                                        '  ${lateDurationLabel(day.attendance.lateMinutes)} late',
                                    style: const TextStyle(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            softWrap: false,
                          ),
                        ),
                        DataCell(
                          Text.rich(
                            TextSpan(
                              text: day.checkOut == null
                                  ? '\u2014'
                                  : DateTimeUtils.formatTime(day.checkOut!),
                              children: [
                                if (day.attendance.autoClockedOut)
                                  const TextSpan(
                                    text: '  Auto',
                                    style: TextStyle(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            softWrap: false,
                          ),
                        ),
                        DataCell(
                          Text(
                            day.worked == null
                                ? '\u2014'
                                : '${day.worked!.inHours}h ${day.worked!.inMinutes.remainder(60)}m',
                            softWrap: false,
                          ),
                        ),
                        DataCell(
                          Tooltip(
                            message:
                                day.status == AttendanceHistoryStatus.missing
                                ? (day.checkOut == null
                                      ? 'Clock-out entry is missing.'
                                      : 'Session times need correction.')
                                : day.status.label,
                            child: Text(
                              day.status.label,
                              softWrap: false,
                              style: AppText.label.copyWith(
                                color: day.status.color,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
