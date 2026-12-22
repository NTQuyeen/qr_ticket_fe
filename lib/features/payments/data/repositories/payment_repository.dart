import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/payment_response.dart';
import '../models/vnpay_models.dart';

class PaymentRepository {
  final Dio _dio;

  PaymentRepository(this._dio);

  Future<VnpayCreateUrlResponse> createVnpayUrl(int bookingId) async {
    try {
      final response = await _dio.post(ApiEndpoints.createVnpayUrl(bookingId));
      return VnpayCreateUrlResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Dữ liệu tạo URL VNPay không đúng định dạng.');
    } on TypeError {
      throw const ApiException('Không thể đọc dữ liệu URL VNPay từ máy chủ.');
    }
  }

  Future<VnpayVerifyResponse> verifyVnpayReturn(
    Map<String, String> params,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyVnpayReturn,
        data: params,
      );
      return VnpayVerifyResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Dữ liệu xác thực VNPay không đúng định dạng.');
    } on TypeError {
      throw const ApiException(
        'Không thể đọc kết quả xác thực VNPay từ máy chủ.',
      );
    }
  }

  Future<void> cancelPendingBooking(int bookingId) async {
    try {
      await _dio.post(ApiEndpoints.cancelPendingPayment(bookingId));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<PaymentResponse>> getPaymentHistory(int bookingId) async {
    try {
      final response = await _dio.get(ApiEndpoints.bookingPayments(bookingId));
      final list = response.data as List<dynamic>;
      return list
          .map(
            (item) => PaymentResponse.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException(
        'Lịch sử thanh toán trả về không đúng định dạng.',
      );
    } on TypeError {
      throw const ApiException('Không thể đọc lịch sử thanh toán từ máy chủ.');
    }
  }
}
