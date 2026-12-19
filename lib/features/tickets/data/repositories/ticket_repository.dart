import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/ticket_type.dart';
import '../models/ticket_type_request.dart';

import '../../../../core/network/api_exception.dart';
import '../../../bookings/data/models/booking_response.dart';

class TicketRepository {
  final Dio _dio;

  TicketRepository(this._dio);

  // Lấy danh sách loại vé dành cho người tham gia.
  Future<List<TicketType>> getTicketTypes(int eventId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.eventTicketTypes(eventId),
    );

    return _parseTicketTypeList(response.data);
  }

  // Lấy danh sách loại vé dành cho Organizer.
  // Dùng để đối chiếu khi cần thử lại thao tác tạo vé.
  Future<List<TicketType>> getOrganizerTicketTypes(int eventId) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.organizerEventTicketType(eventId),
    );

    return _parseTicketTypeList(response.data);
  }

  // Tạo một loại vé cho sự kiện.
  Future<TicketType> createTicketType(
    int eventId,
    TicketTypeRequest request,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.organizerEventTicketType(eventId),
      data: request.toJson(),
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu loại vé trả về không hợp lệ.');
    }

    return TicketType.fromJson(Map<String, dynamic>.from(response.data));
  }

  // Chuyển JSON array thành danh sách TicketType.
  List<TicketType> _parseTicketTypeList(dynamic data) {
    if (data is! List) {
      throw const FormatException(
        'API loại vé phải trả về một danh sách JSON.',
      );
    }

    return data.map((item) {
      if (item is! Map) {
        throw const FormatException('Dữ liệu một loại vé không hợp lệ.');
      }

      return TicketType.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // Cập nhật thông tin một loại vé
  Future<TicketType> updateTicketType(
    int eventId,
    int ticketTypeId,
    TicketTypeRequest request,
  ) async {
    final response = await _dio.put<dynamic>(
      ApiEndpoints.organizerTicketTypeDetail(eventId, ticketTypeId),
      data: request.toJson(),
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu loại vé trả về không hợp lệ.');
    }
    return TicketType.fromJson(Map<String, dynamic>.from(response.data));
  }

  // Xóa 1 loại vé của sự kiện
  Future<void> deleteTicketType(int eventId, int ticketTypeId) async {
    await _dio.delete<dynamic>(
      ApiEndpoints.organizerTicketTypeDetail(eventId, ticketTypeId),
    );
  }

  // Lấy danh sách vé QR của Participant hiện tại.
  Future<List<TicketResponse>> getMyTickets() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.tickets);
      final data = response.data;

      if (data is! List) {
        throw const FormatException(
          'API danh sách vé phải trả về một danh sách JSON.',
        );
      }
      return data.map((item) {
        if (item is! Map) {
          throw const FormatException('Dữ liệu một vé không hợp lệ.');
        }
        return TicketResponse.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
