import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({
    required this.message,
    this.description,
    this.icon = LucideIcons.inbox,
    super.key,
  });

  final String message;
  final String? description;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: AppColors.hint),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center, style: AppText.heading),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
        ],
      ),
    ),
  );
}
