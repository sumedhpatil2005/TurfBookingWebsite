import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../network/api_client.dart';
import '../domain/turf.dart';

final turfRepositoryProvider = Provider<TurfRepository>((ref) {
  return TurfRepository(ref.read(dioProvider));
});

class TurfRepository {
  final Dio _dio;

  TurfRepository(this._dio);

  Future<List<Turf>> getAllTurfs() async {
    try {
      final response = await _dio.get('/turfs');
      return (response.data as List).map((e) => Turf.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch turfs';
    }
  }

  Future<List<Turf>> getAllTurfsAdmin() async {
    try {
      final response = await _dio.get('/turfs/admin/all');
      return (response.data as List).map((e) => Turf.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch all turfs';
    }
  }

  Future<Turf> getTurfById(String id) async {
    try {
      final response = await _dio.get('/turfs/$id');
      return Turf.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch turf details';
    }
  }

  Future<List<Turf>> getMyTurfs() async {
    try {
      final response = await _dio.get('/turfs/my');
      return (response.data as List).map((e) => Turf.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch my turfs';
    }
  }

  Future<Turf> createTurf(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/turfs', data: data);
      return Turf.fromJson(response.data['turf']);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to create turf';
    }
  }

  Future<Turf> updateTurf(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/turfs/$id', data: data);
      return Turf.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to update turf';
    }
  }
}
