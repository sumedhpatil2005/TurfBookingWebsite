import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../network/api_client.dart';
import '../domain/admin_stats.dart';

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.read(dioProvider));
});

class StatsRepository {
  final Dio _dio;

  StatsRepository(this._dio);

  Future<AdminStats> getAdminStats() async {
    try {
      final response = await _dio.get('/stats/admin');
      return AdminStats.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to load stats';
    }
  }
}
