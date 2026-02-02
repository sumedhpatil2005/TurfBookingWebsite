import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../network/api_client.dart';
import '../domain/game.dart';

final gameRepositoryProvider = Provider<GameRepository>((ref) {
  return GameRepository(ref.read(dioProvider));
});

class GameRepository {
  final Dio _dio;

  GameRepository(this._dio);

  Future<List<Game>> getGames() async {
    try {
      final response = await _dio.get('/games');
      return (response.data as List).map((e) => Game.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch games';
    }
  }

  Future<Game> createGame(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/games', data: data);
      return Game.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to create game';
    }
  }

  Future<void> joinGame(String gameId) async {
    try {
      await _dio.post('/games/$gameId/join');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to join game';
    }
  }

  Future<List<Game>> getMyHostedGames() async {
    try {
      final response = await _dio.get('/games/my-hosted');
      return (response.data as List).map((e) => Game.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch hosted games';
    }
  }
}
