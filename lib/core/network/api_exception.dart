import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    String? serverMessage;

    if (data is Map) {
      final value = data['message'] ?? data['error'];
      if (value is String && value.trim().isNotEmpty) {
        serverMessage = value;
      }
    }
    if (statusCode == 401) {
      return ApiException(
        serverMessage ?? 'Thông tin đăng nhập không hợp lệ',
        statusCode: statusCode,
      );
    }

    if (statusCode == 403) {
      return ApiException(
        serverMessage ?? 'Bạn không có quyền thực hiện thao tác này',
        statusCode: statusCode,
      );
    }

    if (statusCode != null) {
      return ApiException(
        serverMessage ?? 'Yêu cầu thất bại (HTTP $statusCode)',
        statusCode: statusCode,
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Kết nối đến máy chủ bị quá thời gian.');

      case DioExceptionType.connectionError:
        return const ApiException(
          'Không thể kết nối đến máy chủ. Vui lòng kiểm tra mạng hoặc server.',
        );

      case DioExceptionType.cancel:
        return const ApiException('Yêu cầu đã bị hủy.');

      default:
        return const ApiException('Đã xảy ra lỗi khi gọi API.');
    }
  }
  @override
  String toString() => message;
}
