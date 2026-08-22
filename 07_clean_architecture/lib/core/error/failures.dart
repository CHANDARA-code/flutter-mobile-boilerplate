/// Base class for all domain and data failures
abstract class Failure {
  final String message;
  final int? code;

  const Failure([this.message = 'Failure occurred', this.code]);

  @override
  String toString() => '$runtimeType: $message${code != null ? ' (code: $code)' : ''}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ (code?.hashCode ?? 0);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server failure occurred', super.code]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache failure occurred', super.code]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network connection failure', super.code]);
}
