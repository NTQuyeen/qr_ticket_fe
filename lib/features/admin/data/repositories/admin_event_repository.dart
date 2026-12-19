import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../events/data/models/event.dart';
import '../../../../core/network/api_exception.dart';

class AdminEventRepository {
  final Dio _dio;

  AdminEventRepository(this._dio);

  Future<List<Event>> getAllEvents() async {
    final response = await _dio.get(ApiEndpoints.adminEvents);

    if (response.data is! List) {
      throw const FormatException('Dữ liệu danh sách sự kiện không hợp lệ.');
    }

    return (response.data as List).map((item) {
      if (item is! Map) {
        throw const FormatException('Dữ liệu sự kiện không phải JSON Object.');
      }
      return Event.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<Event> cancelEvent(int eventId) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.cancelAdminEvent(eventId),
      );
      final data = response.data;
      if (data is! Map) {
        throw const FormatException('Dữ liệu sự kiện trả về không hợp lệ.');
      }
      return Event.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
