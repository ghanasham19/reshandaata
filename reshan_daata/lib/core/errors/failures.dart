import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures across the application.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Specific failure representation for authentication-related errors.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Specific failure representation for network or timeout issues.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Specific failure representation for Firestore/Database errors.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}