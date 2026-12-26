import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, {this.onUnauthorized});

  final TokenStorage _tokenStorage;
  final void Function()? onUnauthorized;

  Future<void>? _pendingClearFuture;
  String? _clearingToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (!options.path.startsWith('/api/auth/')) {
        final token = await _tokenStorage.getToken();

        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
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
    final authHeader = err.requestOptions.headers['Authorization']?.toString();
    final failedToken = _extractBearerToken(authHeader);

    // Chỉ xóa phiên đúng 1 lần cho cùng một token hết hạn và không bao giờ xóa nhầm phiên mới vừa đăng nhập.
    if (statusCode == 401 &&
        failedToken != null &&
        failedToken.isNotEmpty &&
        !path.startsWith('/api/auth/')) {
      await _handleUnauthorizedOnce(failedToken);
    }

    handler.next(err);
  }

  String? _extractBearerToken(String? header) {
    if (header == null) return null;
    const prefix = 'Bearer ';
    if (!header.startsWith(prefix)) return null;
    return header.substring(prefix.length).trim();
  }

  Future<void> _handleUnauthorizedOnce(String failedToken) async {
    if (_pendingClearFuture != null && _clearingToken == failedToken) {
      await _pendingClearFuture;
      return;
    }

    // Đặt khóa ĐỒNG BỘ trước mọi lệnh await để gom các lỗi 401 xảy ra song song vào cùng 1 lượt xử lý.
    _clearingToken = failedToken;
    final future = () async {
      final currentToken = await _tokenStorage.getToken();
      if (currentToken == null || currentToken != failedToken) {
        return;
      }
      try {
        await _tokenStorage.clearSession();
      } catch (_) {}
      onUnauthorized?.call();
    }();
    _pendingClearFuture = future;

    try {
      await future;
    } finally {
      if (identical(_pendingClearFuture, future)) {
        _pendingClearFuture = null;
        _clearingToken = null;
      }
    }
  }
}
