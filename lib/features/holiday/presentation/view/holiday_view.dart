import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_colors.dart';
import 'package:attendance_flutter/core/common/app_top_bar.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/holiday/presentation/widgets/holiday_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HolidayView extends ConsumerStatefulWidget {
  const HolidayView({super.key});

  @override
  ConsumerState<HolidayView> createState() => _HolidayViewState();
}

class _HolidayViewState extends ConsumerState<HolidayView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() =>
      ref.read(holidayViewModelProvider.notifier).getHolidays();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: const AppTopBar(title: 'Holidays', automaticallyImplyLeading: true),
    body: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          color: HolidayColors.red,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: HolidaySection(
                  showHeader: false,
                  showCard: false,
                  calendarHeight: (constraints.maxHeight - 260).clamp(
                    320.0,
                    520.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
