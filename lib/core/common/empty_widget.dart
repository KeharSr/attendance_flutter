import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Shown when there is nothing to list or the data failed to load.
class EmptyWidget extends StatelessWidget {
  const EmptyWidget({
    required this.message,
    this.description,
    this.onRetry,
    super.key,
  });

  final String message;
  final String? description;

  /// Loads the data again. The button is hidden when null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/man.png',
            width: 200,
            height: 200,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: AppText.heading),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(LucideIcons.refreshCw, size: 16),
              label: const Text('Try again'),
            ),
          ],
        ],
      ),
    ),
  );
}
