import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';

abstract interface class TriviaRepository {
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  });
  Future<void> preloadImage(String url);
  Future<int> saveGameResult(TriviaGameResult result);
}
