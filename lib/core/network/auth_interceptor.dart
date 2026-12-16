import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, {this.onUnauthorized});

  final TokenStorage _tokenStorage;
  final void Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _tokenStorage.getToken();

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: 'Không thể đọc thông tin phiên đăng nhập.',
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final hasAuthHeader =
        err.requestOptions.headers['Authorization'] != null;

    // Nếu token hết hạn hoặc bị vô hiệu hóa trên API cần xác thực, tự động xóa phiên đăng nhập.
    if (statusCode == 401 && hasAuthHeader && !path.startsWith('/api/auth/')) {
      try {
        await _tokenStorage.clearSession();
      } catch (_) {}
      onUnauthorized?.call();
    }

    handler.next(err);
  }
}
