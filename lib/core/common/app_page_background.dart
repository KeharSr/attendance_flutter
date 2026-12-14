import 'package:material_ui/material_ui.dart';

class AppPageBackground extends StatelessWidget {
  const AppPageBackground({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.expand(child: child);
}
