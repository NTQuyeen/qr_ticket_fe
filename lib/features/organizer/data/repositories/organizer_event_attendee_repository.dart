import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/organizer_event_attendee.dart';

class OrganizerEventAttendeeRepository {
  final Dio _dio;

  OrganizerEventAttendeeRepository(this._dio);

  Future<List<OrganizerEventAttendee>> getAttendees(int eventId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.organizerEventAttendees(eventId),
    );
    if (response.data is! List) {
      throw const FormatException('Dữ liệu người tham dự không hợp lệ.');
    }
    return (response.data as List)
        .map(
          (item) => OrganizerEventAttendee.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }
}
