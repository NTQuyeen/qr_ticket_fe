import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/admin_dashboard.dart';

class AdminDashboardRepository {
  final Dio dio;

  AdminDashboardRepository(this.dio);

  Future<AdminDashboard> getDashboard() async {
    final response = await dio.get(ApiEndpoints.adminDashboard);
    final data = Map<String, dynamic>.from(response.data);
    return AdminDashboard.fromJson(data);
  }
}
