import 'package:dio/dio.dart';
import '../../errors/failures.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    Failure failure;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        failure = const NetworkFailure('Network connection timed out. Working in offline mode.');
        break;

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          failure = UnauthorizedFailure('Unauthorized access ($statusCode).', statusCode);
        } else if (statusCode == 422) {
          failure = const ValidationFailure('Validation failed.', statusCode: 422);
        } else {
          failure = ServerFailure('Server returned error status $statusCode.', statusCode);
        }
        break;

      default:
        failure = const ServerFailure('An unexpected network error occurred.');
        break;
    }

    final customizedError = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: failure,
      message: failure.message,
    );

    return handler.next(customizedError);
  }
}
