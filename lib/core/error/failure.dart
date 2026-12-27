import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure({
     this.statusCode,
    super.message = 'Failure from server',
  });

  final int? statusCode;

  @override
  List<Object?> get props => [statusCode, message];
}

/// The clock-in was refused because the user is late and gave no reason.
class LateReasonRequiredFailure extends Failure {
  const LateReasonRequiredFailure({
    required super.message,
    required this.lateMinutes,
  });

  final int lateMinutes;

  @override
  List<Object?> get props => [message, lateMinutes];
}
