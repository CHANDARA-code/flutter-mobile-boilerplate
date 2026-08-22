import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {

  AuthInterceptor({this.tokenProvider});
  final String Function()? tokenProvider;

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
