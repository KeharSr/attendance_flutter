import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/features/dashboard/domain/entity/attendance_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// A separate provider per month prevents a slower old request replacing the
// currently selected month's records. Disposing the screen releases its data.
final attendanceHistoryProvider = FutureProvider.autoDispose
    .family<List<AttendanceEntity>, DateTime>((ref, month) async {
      final result = await ref.watch(attendanceHistoryUsecaseProvider)(month);
      return result.fold((failure) => throw failure, (records) => records);
    }, retry: (retryCount, error) => null);
