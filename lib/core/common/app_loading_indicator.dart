import 'package:material_ui/material_ui.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = 32,
    this.strokeWidth = 3,
    this.color,
    this.backgroundColor,
    this.label = 'Loading',
  });

  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final indicatorColor = color ?? colorScheme.primary;
    final trackColor =
        backgroundColor ?? indicatorColor.withValues(alpha: 0.16);

    return Semantics(
      label: label,
      liveRegion: true,
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
          backgroundColor: trackColor,
          strokeCap: StrokeCap.round,
        ),
      ),
    );
  }
}
