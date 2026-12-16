import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../events/data/models/event.dart';

class FavoriteRepository {
  final Dio _dio;

  FavoriteRepository(this._dio);

  Future<List<Event>> getFavorites() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.favorites);
      final data = response.data;

      if (data is! List) {
        throw const FormatException(
          'API sự kiện yêu thích phải trả về một JSON array.',
        );
      }
      return data.map((item) {
        if (item is! Map) {
          throw const FormatException(
            'Một phần tử sự kiện yêu thích không phải JSON object.',
          );
        }
        return Event.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> addFavorite(int eventId) async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.favoriteEvent(eventId));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> removeFavorite(int eventId) async {
    try {
      await _dio.delete<dynamic>(ApiEndpoints.favoriteEvent(eventId));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
