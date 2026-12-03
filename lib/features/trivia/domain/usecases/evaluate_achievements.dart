import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';

class EvaluateAchievements {
  const EvaluateAchievements();

  static const int _fiveGamesThreshold = 5;
  static const int _streakThreshold = 5;
  static const int _score1000Threshold = 1000;
  static const int _score5000Threshold = 5000;

  List<Achievement> call({
    required TriviaGameResult latestResult,
    required TriviaStatsSnapshot stats,
  }) {
    final maxStreak = _maxCorrectStreak(latestResult);
    final unlocked = <Achievement>[];

    void check(Achievement achievement, bool condition) {
      if (condition && !stats.alreadyUnlocked.contains(achievement)) {
        unlocked.add(achievement);
      }
    }

    check(Achievement.firstGame, stats.totalGamesPlayed >= 1);
    check(
      Achievement.perfectScore,
      latestResult.totalQuestions > 0 &&
          latestResult.correctAnswers == latestResult.totalQuestions,
    );
    check(Achievement.fiveGames, stats.totalGamesPlayed >= _fiveGamesThreshold);
    check(Achievement.streakFive, maxStreak >= _streakThreshold);
    check(Achievement.score1000, stats.cumulativeScore >= _score1000Threshold);
    check(Achievement.score5000, stats.cumulativeScore >= _score5000Threshold);

    return List<Achievement>.unmodifiable(unlocked);
  }

  int _maxCorrectStreak(TriviaGameResult result) {
    var current = 0;
    var best = 0;
    for (final answer in result.answers) {
      if (answer.correct) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }
}
