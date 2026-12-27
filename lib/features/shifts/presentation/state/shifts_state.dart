import 'package:attendance_flutter/features/shifts/domain/entity/shifts_entity.dart';
import 'package:equatable/equatable.dart';

class ShiftsState extends Equatable {
  final String successMessage;
  final String errorMessage;
  final bool isShiftLoading;

  /// Null when the user has no shift.
  final ShiftsEntity? shift;

  const ShiftsState({
    required this.successMessage,
    required this.errorMessage,
    required this.isShiftLoading,
    this.shift,
  });

  factory ShiftsState.inital() {
    return ShiftsState(
      successMessage: '',
      errorMessage: '',
      isShiftLoading: false,
    );
  }

  ShiftsState copyWith({
    String? successMessage,
    String? errorMessage,
    bool? isShiftLoading,
    Object? shift = _notProvided,
  }) {
    return ShiftsState(
      successMessage: successMessage ?? this.successMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      isShiftLoading: isShiftLoading ?? this.isShiftLoading,
      shift: identical(shift, _notProvided)
          ? this.shift
          : shift as ShiftsEntity?,
    );
  }

  static const _notProvided = Object();

  @override
  List<Object?> get props => [
    successMessage,
    errorMessage,
    isShiftLoading,
    shift,
  ];
}
