import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/event.dart';
import '../models/event_category.dart';
import '../models/event_request.dart';
import 'dart:typed_data';
import '../../../../core/network/api_exception.dart';

class EventRemoteDataSource {
  final Dio _dio;

  EventRemoteDataSource(this._dio);

  // -------------------------
  // Public events
  // -------------------------

  Future<List<Event>> getEvents({
    String? keyword,
    int? categoryId,
    String? timeFilter,
    String? priceType,
    String? sortBy,
  }) async {
    final queryParameters = <String, dynamic>{};

    final trimmedKeyword = keyword?.trim();
    if (trimmedKeyword != null && trimmedKeyword.isNotEmpty) {
      queryParameters['keyword'] = trimmedKeyword;
    }
    if (categoryId != null) {
      queryParameters['categoryId'] = categoryId;
    }
    if (timeFilter != null && timeFilter != 'ALL') {
      queryParameters['timeFilter'] = timeFilter;
    }
    if (priceType != null && priceType != 'ALL') {
      queryParameters['priceType'] = priceType;
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParameters['sortBy'] = sortBy;
    }
    final response = await _dio.get<dynamic>(
      ApiEndpoints.events,
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    return _parseEventList(response.data);
  }

  Future<Event> getEventById(int id) async {
    final response = await _dio.get<dynamic>(ApiEndpoints.eventDetail(id));

    return _parseEvent(response.data);
  }

  Future<List<Event>> getEventsByCategory(int categoryId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.eventsByCategory(categoryId),
    );

    return _parseEventList(response.data);
  }

  // -------------------------
  // Categories
  // -------------------------

  Future<List<EventCategory>> getCategories() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.categories);

    final data = response.data;

    if (data is! List) {
      throw const FormatException('API danh mục phải trả về một JSON array.');
    }

    return data.map((item) {
      if (item is! Map) {
        throw const FormatException('Dữ liệu một danh mục không hợp lệ.');
      }

      return EventCategory.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // -------------------------
  // Organizer - Event CRUD
  // -------------------------

  Future<List<Event>> getMyEvents() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.organizerEvents);

    return _parseEventList(response.data);
  }

  Future<Event> getMyEventById(int eventId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.organizerEventDetail(eventId),
    );

    return _parseEvent(response.data);
  }

  Future<Event> createEvent(EventRequest request) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.organizerEvents,
      data: request.toJson(),
    );

    return _parseEvent(response.data);
  }

  Future<Event> updateEvent(int eventId, EventRequest request) async {
    final response = await _dio.put<dynamic>(
      ApiEndpoints.organizerEventDetail(eventId),
      data: request.toJson(),
    );

    return _parseEvent(response.data);
  }

  Future<void> deleteEvent(int eventId) async {
    await _dio.delete<dynamic>(ApiEndpoints.organizerEventDetail(eventId));
  }

  Future<Event> publishEvent(int eventId) async {
    final response = await _dio.patch<dynamic>(
      ApiEndpoints.publishOrganizerEvent(eventId),
    );

    return _parseEvent(response.data);
  }

  Future<Event> cancelEvent(int eventId) async {
    final response = await _dio.patch<dynamic>(
      ApiEndpoints.cancelOrganizerEvent(eventId),
    );

    return _parseEvent(response.data);
  }

  Future<String> uploadEventImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      });

      final response = await _dio.post<dynamic>(
        ApiEndpoints.organizerEventImageUpload,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final data = response.data;
      if (data is! Map || data['imageUrl'] is! String) {
        throw const FormatException('API tải ảnh trả về sai định dạng.');
      }
      return data['imageUrl'] as String;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  // -------------------------
  // JSON parsing helpers
  // -------------------------

  Event _parseEvent(dynamic data) {
    if (data is! Map) {
      throw const FormatException('Dữ liệu chi tiết sự kiện không hợp lệ.');
    }

    return Event.fromJson(Map<String, dynamic>.from(data));
  }

  List<Event> _parseEventList(dynamic data) {
    if (data is! List) {
      throw const FormatException(
        'API danh sách sự kiện phải trả về một JSON array.',
      );
    }

    return data.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Một phần tử sự kiện không phải JSON object.',
        );
      }

      return Event.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }
}
