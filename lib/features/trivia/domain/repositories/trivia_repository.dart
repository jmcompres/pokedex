import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';

abstract interface class TriviaRepository {
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  });
  Future<void> preloadImage(String url);
  Future<int> saveGameResult(TriviaGameResult result);
  Stream<List<TriviaRankingEntry>> watchTopRanking({int limit = 10});
  Stream<Map<Achievement, DateTime>> watchUnlockedAchievements();
  Future<TriviaStatsSnapshot> getStatsSnapshot();
  Future<void> unlockAchievements(
    List<Achievement> achievements,
    DateTime unlockedAt,
  );
}
