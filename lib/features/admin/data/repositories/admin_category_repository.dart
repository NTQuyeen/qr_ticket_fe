import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../events/data/models/event_category.dart';


class AdminCategoryRepository {
  final Dio _dio;

  AdminCategoryRepository(this._dio);

  Future<List<EventCategory>> getCategories() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.adminCategories);

    if (response.data is! List) {
      throw const FormatException('Dữ liệu danh mục không hợp lệ.');
    }
    return (response.data as List).map((item) {
      if (item is! Map) {
        throw const FormatException('Một danh mục không phải JSON Object.');
      }
      return EventCategory.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<EventCategory> createCategory({
    required String name,
    String? description,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.adminCategories,
      data: {'name': name, 'description': description},
    );

    return EventCategory.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<EventCategory> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final response = await _dio.put(
      '${ApiEndpoints.adminCategories}/$id',
      data: {'name': name, 'description': description},
    );
    return EventCategory.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deleteCategory(int id) async {
    await _dio.delete<dynamic>('${ApiEndpoints.adminCategories}/$id');
  }
}
