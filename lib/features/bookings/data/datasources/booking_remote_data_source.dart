import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/booking_request.dart';
import '../models/booking_response.dart';

class BookingRemoteDataSource {
  final Dio dio;
  BookingRemoteDataSource(this.dio);

  // 👉 1. ĐÃ SỬA: Đổi Future<BookingItemResponse> thành Future<BookingResponse>
  Future<BookingResponse> createBooking(BookingRequest request) async {
    try {
      final response = await dio.post(
        ApiEndpoints.bookings,
        data: request.toJson(),
      );
      // Ép kiểu an toàn qua Map.from
      return BookingResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Dữ liệu Booking trả về không đúng định dạng.');
    } on TypeError {
      throw const ApiException('Không thể đọc dữ liệu booking từ máy chủ.');
    }
  }

  Future<List<BookingResponse>> getMyBookings() async {
    try {
      final response = await dio.get(ApiEndpoints.bookings);

      final data = response.data as List<dynamic>;

      return data
          .map(
            (item) => BookingResponse.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException(
        'Danh sách Booking trả về không đúng định dạng.',
      );
    } on TypeError {
      throw const ApiException('Không thể đọc danh sách Booking từ máy chủ.');
    }
  }

  Future<BookingResponse> getBookingById(int id) async {
    try {
      final response = await dio.get('${ApiEndpoints.bookings}/$id');

      return BookingResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Chi tiết Booking trả về không đúng định dạng.');
    } on TypeError {
      throw const ApiException('Không thể đọc chi tiết Booking từ máy chủ.');
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      await dio.patch(ApiEndpoints.cancelBooking(bookingId));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
