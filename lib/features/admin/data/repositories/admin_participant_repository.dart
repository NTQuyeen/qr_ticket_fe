import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/admin_participant.dart';

class AdminParticipantRepository {
  final Dio _dio;

  AdminParticipantRepository(this._dio);

  Future<List<AdminParticipant>> getParticipants() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.adminParticipants);
    if (response.data is! List) {
      throw const FormatException('Dữ liệu người tham gia không hợp lệ.');
    }
    return (response.data as List).map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Một người tham gia không phải JSON Object.',
        );
      }
      return AdminParticipant.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<AdminParticipant> getParticipantById(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiEndpoints.adminParticipants}/$id',
    );

    if (response.data is! Map) {
      throw const FormatException('Thông tin người tham gia không hợp lệ.');
    }

    return AdminParticipant.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<AdminParticipant> updateParticipant({
    required int id,
    required String name,
    required String email,
  }) async {
    final response = await _dio.put<dynamic>(
      '${ApiEndpoints.adminParticipants}/$id',
      data: {'name': name, 'email': email},
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu sau cập nhật không hợp lệ.');
    }

    return AdminParticipant.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deactivateParticipant(int id) async {
    await _dio.delete<dynamic>('${ApiEndpoints.adminParticipants}/$id');
  }
}
