import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure({String message = 'Server Error', String? code})
      : super(message, code: code);
}

class CacheFailure extends Failure {
  const CacheFailure({String message = 'Cache Error', String? code})
      : super(message, code: code);
}

class NetworkFailure extends Failure {
  const NetworkFailure({String message = 'Network Connection Error', String? code})
      : super(message, code: code);
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure({String message = 'Authentication Failed', String? code})
      : super(message, code: code);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({String message = 'Unauthorized Access', String? code})
      : super(message, code: code);
}

class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors;
  const ValidationFailure({String message = 'Validation Failed', String? code, this.errors})
      : super(message, code: code);

  @override
  List<Object?> get props => [message, code, errors];
}

class UnknownFailure extends Failure {
  const UnknownFailure({String message = 'Unknown Error occurred', String? code})
      : super(message, code: code);
}
