import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';

class CustomNavigationBar extends StatelessWidget {
  const CustomNavigationBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  static Color _color(Set<WidgetState> states) =>
      states.contains(WidgetState.selected)
      ? AppColors.accent
      : AppColors.muted;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: NavigationBarTheme(
      data: NavigationBarThemeData(
        height: 64,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(size: 22, color: _color(states)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppText.label.copyWith(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: _color(states),
          ),
        ),
      ),
      // Five labels share the width, so cap scaling before they wrap.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onDestinationSelected,
          elevation: 0,
          labelPadding: const EdgeInsets.only(top: 2),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
            NavigationDestination(
              icon: Icon(LucideIcons.clockPlus),
              label: 'Overtime',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.calendarCheck),
              label: 'Leave',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.clipboardCheck),
              label: 'Missing',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    ),
  );
}
