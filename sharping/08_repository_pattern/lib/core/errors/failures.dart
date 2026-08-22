/// Base Failure class for domain & data layer errors
abstract class Failure {

  const Failure(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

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
    super.message = 'A server error occurred. Please try again.',
    int? statusCode = 500,
  ]) : super(statusCode: statusCode);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection detected. Operating in offline mode.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Unable to read or write from local cache.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Authentication token expired or unauthorized.',
    int? statusCode = 401,
  ]) : super(statusCode: statusCode);
}

class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.statusCode = 422,
  });
}
