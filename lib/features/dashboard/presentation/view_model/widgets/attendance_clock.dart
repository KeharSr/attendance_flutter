import 'dart:math' as math;

import 'package:attendance_flutter/core/common/app_card.dart';
import 'package:attendance_flutter/core/common/app_theme.dart';
import 'package:attendance_flutter/core/common/date_time_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Today's session: a dial that fills with time worked, and the clock action.
class AttendanceClock extends StatelessWidget {
  const AttendanceClock({
    required this.now,
    required this.working,
    required this.completed,
    required this.loading,
    required this.elapsed,
    required this.onToggle,
    this.loadingMessage = 'Verifying location...',
    this.checkIn,
    this.fullDayDuration = const Duration(hours: 8),
    super.key,
  }) : assert(fullDayDuration > Duration.zero);

  final DateTime now;
  final bool working;
  final bool completed;
  final bool loading;
  final Duration elapsed;
  final VoidCallback? onToggle;
  final String loadingMessage;
  final DateTime? checkIn;
  final Duration fullDayDuration;

  @override
  Widget build(BuildContext context) {
    final recorded = working || completed;
    final progress = recorded
        ? (elapsed.inMicroseconds / fullDayDuration.inMicroseconds).clamp(
            0.0,
            1.0,
          )
        : 0.0;
    final status = loading && !recorded
        ? loadingMessage
        : working
        ? 'Working'
        : completed
        ? 'Session complete'
        : 'Not clocked in';
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final timer = '${DateTimeUtils.formatDuration(elapsed)}:$seconds';
    final note = loading
        ? (recorded ? loadingMessage : null)
        : completed
        ? 'You can clock in again tomorrow.'
        : working
        ? null
        : 'Your location is verified when you clock in.';

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status,
            textAlign: TextAlign.center,
            style: AppText.label.copyWith(
              color: working ? AppColors.success : AppColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final diameter = math.min(200.0, constraints.maxWidth);
                return Semantics(
                  value: '${(progress * 100).round()}% of the workday',
                  label:
                      'Attendance clock. $status. Local time ${DateTimeUtils.formatTime(now)}.'
                      '${checkIn == null ? '' : ' Clocked in at ${DateTimeUtils.formatTime(checkIn!)}.'}',
                  child: ExcludeSemantics(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: progress, end: progress),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 500),
                      curve: Curves.linear,
                      builder: (context, fill, child) => CustomPaint(
                        painter: AttendanceDialPainter(fill: fill),
                        child: child,
                      ),
                      child: SizedBox(
                        width: diameter,
                        height: diameter,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox.square(
                            dimension: diameter,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: diameter * .22,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    DateTimeUtils.formatTime(now),
                                    style: AppText.title.copyWith(
                                      fontSize: 26,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            timer,
            textAlign: TextAlign.center,
            semanticsLabel: 'Time worked: $timer',
            style: AppText.title.copyWith(
              color: recorded ? AppColors.ink : AppColors.muted,
              fontSize: 24,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Time worked',
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
          const SizedBox(height: 20),
          _action(context),
          if (note != null) ...[
            const SizedBox(height: 10),
            Text(note, textAlign: TextAlign.center, style: AppText.caption),
          ],
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    if (loading) {
      return OutlinedButton(
        onPressed: null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: loadingMessage,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(child: Text('Please wait')),
          ],
        ),
      );
    }
    if (completed) {
      return const OutlinedButton(
        onPressed: null,
        child: Text('Completed for today'),
      );
    }
    // Clocking out ends the day, so it carries less weight than clocking in.
    return working
        ? OutlinedButton(onPressed: onToggle, child: const Text('Clock out'))
        : FilledButton(onPressed: onToggle, child: const Text('Clock in'));
  }
}

/// Elapsed work time on an eight-hour scale. The unworked portion stays neutral.
class AttendanceDialPainter extends CustomPainter {
  const AttendanceDialPainter({required this.fill});
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = size.width;
    final center = Offset(diameter / 2, diameter / 2);
    final stroke = diameter * .065;
    final radius = diameter / 2 - stroke / 2 - 3;
    final ring = Rect.fromCircle(center: center, radius: radius);
    final progress = fill.clamp(0.0, 1.0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(center, radius, paint..color = AppColors.border);
    if (progress > 0) {
      paint.color = AppColors.accent;
      if (progress == 1) {
        canvas.drawCircle(center, radius, paint);
      } else {
        canvas.drawArc(
          ring,
          -math.pi / 2,
          math.pi * 2 * progress,
          false,
          paint..strokeCap = StrokeCap.round,
        );
      }
    }

    final tickRadius = radius - stroke - 6;
    for (var tick = 0; tick < 60; tick++) {
      final major = tick % 5 == 0;
      final angle = tick * math.pi / 30 - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * tickRadius,
        center + direction * (tickRadius - (major ? 9 : 4)),
        Paint()
          ..color = major ? AppColors.fieldBorder : AppColors.border
          ..strokeWidth = major ? 1.5 : 1
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(AttendanceDialPainter oldDelegate) =>
      fill != oldDelegate.fill;
}
