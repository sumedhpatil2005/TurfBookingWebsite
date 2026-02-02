import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/game.dart';
import '../data/game_repository.dart';

final gameControllerProvider =
    StateNotifierProvider<GameController, AsyncValue<List<Game>>>((ref) {
      return GameController(ref.read(gameRepositoryProvider));
    });

final hostedGamesControllerProvider =
    StateNotifierProvider<HostedGamesController, AsyncValue<List<Game>>>((ref) {
      return HostedGamesController(ref.read(gameRepositoryProvider));
    });

class GameController extends StateNotifier<AsyncValue<List<Game>>> {
  final GameRepository _repository;

  GameController(this._repository) : super(const AsyncLoading()) {
    getGames();
  }

  Future<void> getGames() async {
    state = const AsyncLoading();
    try {
      final games = await _repository.getGames();
      state = AsyncData(games);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> createGame(Map<String, dynamic> data) async {
    try {
      await _repository.createGame(data);
      await getGames();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> joinGame(String gameId) async {
    try {
      await _repository.joinGame(gameId);
      await getGames(); // Refresh list to show increased count/removal
    } catch (e) {
      rethrow;
    }
  }
}

class HostedGamesController extends StateNotifier<AsyncValue<List<Game>>> {
  final GameRepository _repository;

  HostedGamesController(this._repository) : super(const AsyncLoading());

  Future<void> getMyHostedGames() async {
    state = const AsyncLoading();
    try {
      final games = await _repository.getMyHostedGames();
      state = AsyncData(games);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
