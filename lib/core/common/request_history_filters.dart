import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';

class RequestHistoryFilters extends StatelessWidget {
  const RequestHistoryFilters({
    required this.year,
    required this.month,
    required this.loading,
    required this.onYearChanged,
    required this.onMonthChanged,
    this.keyPrefix = 'request',
    super.key,
  });

  final String keyPrefix;
  final int year;
  final int month;
  final bool loading;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;

  static const _chevron = Icon(
    LucideIcons.chevronDown,
    size: 18,
    color: AppColors.muted,
  );

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = {
      for (var y = currentYear - 10; y <= currentYear + 5; y++) y,
      year,
    }.toList()..sort((a, b) => b.compareTo(a));
    final yearField = Semantics(
      label: 'Year',
      child: DropdownButtonFormField<int>(
        key: ValueKey('$keyPrefix-year-$year'),
        initialValue: year,
        isExpanded: true,
        style: AppText.body,
        icon: _chevron,
        decoration: const InputDecoration(),
        items: [
          for (final value in years)
            DropdownMenuItem(value: value, child: Text('$value')),
        ],
        onChanged: loading
            ? null
            : (value) {
                if (value != null) onYearChanged(value);
              },
      ),
    );
    final monthField = Semantics(
      label: 'Month',
      child: DropdownButtonFormField<int>(
        key: ValueKey('$keyPrefix-month-$month'),
        initialValue: month,
        isExpanded: true,
        style: AppText.body,
        icon: _chevron,
        decoration: const InputDecoration(),
        items: [
          for (var value = 1; value <= 12; value++)
            DropdownMenuItem(
              value: value,
              child: Text(DateFormat.MMMM().format(DateTime(2000, value))),
            ),
        ],
        onChanged: loading
            ? null
            : (value) {
                if (value != null) onMonthChanged(value);
              },
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(14) > 20) {
            return Column(
              children: [monthField, const SizedBox(height: 12), yearField],
            );
          }
          return Row(
            children: [
              Expanded(flex: 3, child: monthField),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: yearField),
            ],
          );
        },
      ),
    );
  }
}
