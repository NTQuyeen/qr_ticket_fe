import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/admin_organizer.dart';

class AdminOrganizerRepository {
  final Dio _dio;

  AdminOrganizerRepository(this._dio);

  //Lấy ds Organizer
  Future<List<AdminOrganizer>> getOrganizers() async {
    final response = await _dio.get(ApiEndpoints.adminOrganizers);
    if (response.data is! List) {
      throw const FormatException('Dữ liệu Organizer không hợp lệ.');
    }
    return (response.data as List).map((item) {
      if (item is! Map) {
        throw const FormatException('Một Organizer không phải JSON Object.');
      }
      return AdminOrganizer.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // Lấy chi tiết Organizer
  Future<AdminOrganizer> getOrganizerById(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiEndpoints.adminOrganizers}/$id',
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu Organizer không hợp lệ.');
    }

    return AdminOrganizer.fromJson(Map<String, dynamic>.from(response.data));
  }

  // Tạo Organizer
  Future<void> createOrganizer({
    required String name,
    required String email,
    required String password,
  }) async {
    await _dio.post<dynamic>(
      ApiEndpoints.adminOrganizers,
      data: {'name': name, 'email': email, 'password': password},
    );
  }

  // Cập nhật Organizer
  Future<AdminOrganizer> updateOrganizer({
    required int id,
    required String name,
    required String email,
  }) async {
    final response = await _dio.put<dynamic>(
      '${ApiEndpoints.adminOrganizers}/$id',
      data: {'name': name, 'email': email},
    );

    if (response.data is! Map) {
      throw const FormatException('Dữ liệu Organizer không hợp lệ.');
    }

    return AdminOrganizer.fromJson(Map<String, dynamic>.from(response.data));
  }

  // Vô hiệu hóa Organizer
  Future<void> deactivateOrganizer(int id) async {
    await _dio.delete<dynamic>('${ApiEndpoints.adminOrganizers}/$id');
  }
}
