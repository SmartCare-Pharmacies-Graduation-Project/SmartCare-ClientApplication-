import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:smartcare/core/api/token_refresher.dart';
import 'package:smartcare/core/token_storage.dart';

class InterceptorsConsumer extends Interceptor {
  final Dio dio;
  final TokenStorage storage = TokenStorage();
  final VoidCallback onUnauthorized;
  final Function(String)? onTokenRefreshed;

  InterceptorsConsumer({
    required this.dio,
    required this.onUnauthorized,
    this.onTokenRefreshed,
  });

  late final TokenRefresher _refresher = TokenRefresher(
    dio,
    onExpired: () => onUnauthorized(),
    onRefreshed: (token) => onTokenRefreshed?.call(token),
  )..refreshIfNeeded();

  bool _isAuthEndpoint(String path) {
    return path.contains('/login') ||
        path.contains('/refresh-token') ||
        path.contains('/sign-up') ||
        path.contains('/logout');
  }


  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthEndpoint(options.path)) {
      return handler.next(options);
    }

    try {
      await _refresher.refreshIfNeeded();
      final token = await storage.getAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } catch (e) {
      handler.next(options);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 &&
        !_isAuthEndpoint(err.requestOptions.path)) {
      debugPrint("❌ 401 → Reactive refresh");

      final token = await _refresher.refresh();
      if (token != null) {
        final options = err.requestOptions;
        options.headers['Authorization'] = 'Bearer $token';
        try {
          return handler.resolve(await dio.fetch(options));
        } catch (_) {}
      }
    }
    handler.next(err);
  }
}
