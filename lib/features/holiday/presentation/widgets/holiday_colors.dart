import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Marks holidays in the calendar; everything else uses [AppColors].
abstract final class HolidayColors {
  static const Color red = AppColors.danger;
}
