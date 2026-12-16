import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/checkin_request.dart';
import '../models/checkin_response.dart';

class CheckInRemoteDataSource {
  final Dio dio;

  CheckInRemoteDataSource(this.dio);

  Future<CheckInResponse> checkIn(CheckInRequest request) async {
    try {
      final response = await dio.post(
        ApiEndpoints.organizerCheckIns,
        data: request.toJson(),
      );
      return CheckInResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Dữ liệu Check-in trả về không đúng định dạng');
    } on TypeError {
      throw const ApiException('Không thể đọc kết quả check-in từ máy chủ');
    }
  }
}
