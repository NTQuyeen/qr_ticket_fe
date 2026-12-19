import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._dio);

  final Dio _dio;

  Future<UserProfile> getProfile() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.profile);
      final data = response.data;
      if (data is! Map) {
        throw const FormatException('API hồ sơ phải trả về một JSON object.');
      }
      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UserProfile> updateProfile({required String name}) async {
    try {
      final response = await _dio.put<dynamic>(
        ApiEndpoints.profile,
        data: {'name': name},
      );
      final data = response.data;
      if (data is! Map) {
        throw const FormatException('API cập nhật hồ sơ trả về sai định dạng.');
      }
      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.patch<dynamic>(
        ApiEndpoints.changePassword,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
