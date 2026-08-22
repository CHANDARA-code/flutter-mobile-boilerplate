import 'package:dio/dio.dart';

/// Injects Bearer authorization token into outgoing HTTP requests
class AuthInterceptor extends Interceptor {
  final String Function()? tokenProvider;

  AuthInterceptor({this.tokenProvider});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (tokenProvider != null) {
      final token = tokenProvider!();
      if (token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';
    return handler.next(options);
  }
}
