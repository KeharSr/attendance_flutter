import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_card.dart';
import 'app_loading_indicator.dart';
import 'app_theme.dart';
import 'empty_widget.dart';

class RequestHistoryList extends StatelessWidget {
  const RequestHistoryList({
    required this.count,
    required this.itemBuilder,
    required this.loading,
    required this.emptyText,
    this.summary,
    this.error,
    this.onRefresh,
    super.key,
  });
  final int count;
  final IndexedWidgetBuilder itemBuilder;
  final bool loading;
  final String emptyText;
  final Widget? summary;
  final String? error;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    if (!loading && count == 0 && error == null) {
      final empty = CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (summary != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: summary,
              ),
            ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyWidget(
              message: emptyText,
              description: 'Requests you submit will show up here.',
              onRetry: onRefresh,
            ),
          ),
        ],
      );
      return onRefresh == null
          ? empty
          : RefreshIndicator(onRefresh: onRefresh!, child: empty);
    }
    return ListView.builder(
      // Bottom space keeps the last card clear of the add button.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: count + 1,
      itemBuilder: (context, index) => index == 0
          ? _header()
          : Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: itemBuilder(context, index - 1),
            ),
    );
  }

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ?summary,
      if (count > 0 || onRefresh != null)
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$count ${count == 1 ? 'request' : 'requests'}',
                  style: AppText.caption,
                ),
              ),
              if (onRefresh != null)
                IconButton(
                  tooltip: 'Refresh history',
                  visualDensity: VisualDensity.compact,
                  onPressed: loading ? null : () => onRefresh!(),
                  icon: const Icon(
                    LucideIcons.refreshCw,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
            ],
          ),
        ),
      if (loading)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: AppLoadingIndicator(size: 24)),
        ),
      if (error != null && count == 0)
        EmptyWidget(
          message: 'Unable to load history',
          description: error,
          onRetry: loading ? null : onRefresh,
        )
      else if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Unable to load history', style: AppText.heading),
                const SizedBox(height: 4),
                Text(error!, style: AppText.caption),
                if (onRefresh != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: loading ? null : () => onRefresh!(),
                    child: const Text('Try again'),
                  ),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}
