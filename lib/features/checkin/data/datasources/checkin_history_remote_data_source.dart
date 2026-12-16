import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/checkin_history_response.dart';

class CheckInHistoryRemoteDataSource {
  final Dio _dio;
  CheckInHistoryRemoteDataSource(this._dio);

  Future<List<CheckInHistoryResponse>> getHistory(int eventId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.organizerCheckIns,
      queryParameters: {'eventId': eventId},
    );
    final data = response.data;

    if (data is! List) {
      throw const FormatException('Dữ liệu lịch sử Check-in không hợp lệ.');
    }
    return data.map((item) {
      if (item is! Map) {
        throw const FormatException('Một bản ghi Check-in không hợp lệ.');
      }

      return CheckInHistoryResponse.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }
}
