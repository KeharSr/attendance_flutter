import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:attendance_flutter/core/common/app_logo.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});
  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                builder: (context, value, child) =>
                    Opacity(opacity: value, child: child),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(size: 80),
                    const SizedBox(height: 20),
                    Text(
                      'GBN Store HRMS',
                      textAlign: TextAlign.center,
                      style: AppText.title.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 32),
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        value: reducedMotion ? .75 : null,
                        strokeWidth: 2,
                        color: AppColors.accent,
                        backgroundColor: AppColors.fill,
                        semanticsLabel: 'Loading GBN Store HRMS',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
