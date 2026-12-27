import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_loading_indicator.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/app_top_bar.dart';
import 'package:attendance_flutter/core/common/empty_widget.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/shifts/presentation/state/shifts_state.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_card.dart';
import 'package:attendance_flutter/features/shifts/presentation/widgets/shift_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ShiftsView extends ConsumerStatefulWidget {
  const ShiftsView({super.key});

  @override
  ConsumerState<ShiftsView> createState() => _ShiftsViewState();
}

class _ShiftsViewState extends ConsumerState<ShiftsView> {
  // Stops the empty message flashing before the first request starts.
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() {
    _requested = true;
    final userId = ref.read(appSharedPrefsProvider).getUserId() ?? '';
    return ref
        .read(shiftsViewModelProvider.notifier)
        .getMyShifts(userId: userId);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shiftsViewModelProvider);
    return Scaffold(
      appBar: const AppTopBar(
        title: 'My shift',
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [_content(state)],
          ),
        ),
      ),
    );
  }

  Widget _content(ShiftsState state) {
    final hasError = state.errorMessage.isNotEmpty;
    final shift = state.shift;
    if (shift == null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: state.isShiftLoading || !_requested
            ? const Center(child: AppLoadingIndicator())
            : EmptyWidget(
                message: hasError
                    ? 'Unable to load your shift'
                    : 'No shift yet',
                description: hasError
                    ? state.errorMessage
                    : 'Your assigned shift will show up here.',
                onRetry: _refresh,
              ),
      );
    }

    final schedule = ShiftSchedule(shift, today: DateTime.now());
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      sliver: SliverToBoxAdapter(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasError) _error(state),
                AppSectionTitle(switch (schedule.status) {
                  ShiftStatus.current => 'Current shift',
                  ShiftStatus.upcoming => 'Upcoming shift',
                  ShiftStatus.past => 'Past shift',
                }),
                if (schedule.status == ShiftStatus.current)
                  CurrentShiftCard(schedule: schedule)
                else
                  ShiftCard(schedule: schedule),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _error(ShiftsState state) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Unable to load your shift', style: AppText.heading),
          const SizedBox(height: 4),
          Text(state.errorMessage, style: AppText.caption),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: state.isShiftLoading ? null : _refresh,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
