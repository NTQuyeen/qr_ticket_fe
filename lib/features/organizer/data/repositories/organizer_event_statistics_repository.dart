import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/organizer_event_statistics.dart';

class OrganizerEventStatisticsRepository {
  final Dio _dio;
  OrganizerEventStatisticsRepository(this._dio);

  Future<OrganizerEventStatistics> getStatistics(int eventId) async {
    final response = await _dio.get(
      ApiEndpoints.organizerEventStatistics(eventId),
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu thống kê sự kiện không hợp lệ');
    }

    return OrganizerEventStatistics.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }
}
