import 'package:material_ui/material_ui.dart';

/// The app icon, cropped past the generous padding in the source image.
class AppLogo extends StatelessWidget {
  const AppLogo({required this.size, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .22),
    child: SizedBox.square(
      dimension: size,
      child: OverflowBox(
        maxWidth: size * 1.38,
        maxHeight: size * 1.38,
        child: Image.asset(
          'assets/images/app_logo.png',
          width: size * 1.38,
          height: size * 1.38,
          semanticLabel: 'GBN Store logo',
        ),
      ),
    ),
  );
}
