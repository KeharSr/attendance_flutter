import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

enum AppSnackBarType { success, error, warning, info }

abstract final class AppSnackBar {
  static const _defaultDuration = Duration(seconds: 4);

  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = _defaultDuration,
  }) {
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    // One neutral surface; only the icon carries the status colour.
    final (icon, iconColor) = switch (type) {
      AppSnackBarType.success => (
        LucideIcons.circleCheck,
        const Color(0xFF6FD3A0),
      ),
      AppSnackBarType.error => (
        LucideIcons.circleAlert,
        const Color(0xFFFF9C94),
      ),
      AppSnackBarType.warning => (
        LucideIcons.triangleAlert,
        const Color(0xFFF2C46D),
      ),
      AppSnackBarType.info => (LucideIcons.info, const Color(0xFF8CCBE8)),
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          backgroundColor: AppColors.ink,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
          content: Semantics(
            liveRegion: true,
            label: trimmedMessage,
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    trimmedMessage,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction,
                ),
        ),
      );
  }

  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message: message,
      type: AppSnackBarType.success,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message: message,
      type: AppSnackBarType.error,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  static void warning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message: message,
      type: AppSnackBarType.warning,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = _defaultDuration,
  }) {
    show(
      context,
      message: message,
      type: AppSnackBarType.info,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  static void hide(BuildContext context) {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  }
}
