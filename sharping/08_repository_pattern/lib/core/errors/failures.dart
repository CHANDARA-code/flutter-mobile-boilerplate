/// Base Failure class for domain & data layer errors
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  String toString() => message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          statusCode == other.statusCode;

  @override
  int get hashCode => message.hashCode ^ statusCode.hashCode;
}

class ServerFailure extends Failure {
  const ServerFailure([
    String message = 'A server error occurred. Please try again.',
    int? statusCode = 500,
  ]) : super(message, statusCode: statusCode);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    String message = 'No internet connection detected. Operating in offline mode.',
    int? statusCode,
  ]) : super(message, statusCode: statusCode);
}

class CacheFailure extends Failure {
  const CacheFailure([
    String message = 'Unable to read or write from local cache.',
    int? statusCode,
  ]) : super(message, statusCode: statusCode);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    String message = 'Authentication token expired or unauthorized.',
    int? statusCode = 401,
  ]) : super(message, statusCode: statusCode);
}

class ValidationFailure extends Failure {
  const ValidationFailure(
    String message, {
    int? statusCode = 422,
  }) : super(message, statusCode: statusCode);
}
