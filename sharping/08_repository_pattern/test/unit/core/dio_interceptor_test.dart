import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/errors/failures.dart';
import 'package:repository_pattern/core/network/interceptors/auth_interceptor.dart';
import 'package:repository_pattern/core/network/interceptors/error_interceptor.dart';

void main() {
  group('Dio Interceptor Unit Tests', () {
    test('AuthInterceptor injects Bearer token and JSON headers', () {
      final interceptor = AuthInterceptor(tokenProvider: () => 'my_jwt_token');
      final options = RequestOptions(path: '/api/v1/posts');

      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(options.headers['Authorization'], equals('Bearer my_jwt_token'));
      expect(options.headers['Accept'], equals('application/json'));
    });

    test('ErrorInterceptor maps 401 response to UnauthorizedFailure', () {
      final interceptor = ErrorInterceptor();
      final requestOptions = RequestOptions(path: '/api/v1/posts');
      final response = Response<dynamic>(requestOptions: requestOptions, statusCode: 401);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );

      final handler = _TestErrorInterceptorHandler();
      interceptor.onError(dioException, handler);

      expect(handler.handledError, isNotNull);
      expect(handler.handledError!.error, isA<UnauthorizedFailure>());
    });

    test('ErrorInterceptor maps connection timeout to NetworkFailure', () {
      final interceptor = ErrorInterceptor();
      final requestOptions = RequestOptions(path: '/api/v1/posts');
      final dioException = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      );

      final handler = _TestErrorInterceptorHandler();
      interceptor.onError(dioException, handler);

      expect(handler.handledError, isNotNull);
      expect(handler.handledError!.error, isA<NetworkFailure>());
    });
  });
}

class _TestErrorInterceptorHandler extends ErrorInterceptorHandler {
  DioException? handledError;

  @override
  void next(DioException err) {
    handledError = err;
  }
}
