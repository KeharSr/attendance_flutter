import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String? id;
  final String name;
  final String phone;
  final String password;
  final String? role;
  final String? organizationId;
  final String? email;
  final String? organizationName;

  const AuthEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
    required this.role,
    this.organizationId,
    this.email,
    this.organizationName,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    role,
    organizationId,
    email,
    organizationName,
  ];
}
