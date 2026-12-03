import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_answer_record.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/usecases/evaluate_achievements.dart';

TriviaGameResult _gameResult({required List<bool> outcomes, int score = 500}) {
  final answers = [
    for (var i = 0; i < outcomes.length; i++)
      TriviaAnswerRecord(
        pokemonId: i + 1,
        selectedPokemonId: outcomes[i] ? i + 1 : 999,
        correct: outcomes[i],
        pointsEarned: outcomes[i] ? 100 : 0,
        elapsedSeconds: 5,
      ),
  ];
  return TriviaGameResult(
    score: score,
    correctAnswers: outcomes.where((o) => o).length,
    totalQuestions: outcomes.length,
    totalElapsedSeconds: outcomes.length * 5,
    playedAt: DateTime(2026, 11, 30, 12, 0),
    answers: answers,
  );
}

void main() {
  const useCase = EvaluateAchievements();

  group('EvaluateAchievements (PFL-28)', () {
    test('desbloquea firstGame en la primera partida sin otros umbrales', () {
      final result = _gameResult(
        outcomes: [
          true,
          false,
          true,
          false,
          false,
          false,
          false,
          false,
          false,
          false,
        ],
        score: 200,
      );
      const stats = TriviaStatsSnapshot(
        totalGamesPlayed: 1,
        cumulativeScore: 200,
        alreadyUnlocked: {},
      );

      final unlocked = useCase(latestResult: result, stats: stats);
      expect(unlocked, [Achievement.firstGame]);
    });

    test('desbloquea perfectScore y streakFive en una partida 10/10', () {
      final result = _gameResult(
        outcomes: List<bool>.filled(10, true),
        score: 2000,
      );
      const stats = TriviaStatsSnapshot(
        totalGamesPlayed: 1,
        cumulativeScore: 2000,
        alreadyUnlocked: {},
      );

      final unlocked = useCase(latestResult: result, stats: stats);
      expect(
        unlocked,
        containsAll([
          Achievement.firstGame,
          Achievement.perfectScore,
          Achievement.streakFive,
          Achievement.score1000,
        ]),
      );
      expect(unlocked, isNot(contains(Achievement.fiveGames)));
      expect(unlocked, isNot(contains(Achievement.score5000)));
    });

    test('evalúa la racha consecutiva de 5 aciertos exactamente', () {
      final brokenStreak = _gameResult(
        outcomes: [
          true,
          true,
          true,
          true,
          false,
          true,
          true,
          true,
          true,
          false,
        ],
        score: 800,
      );
      final validStreak = _gameResult(
        outcomes: [
          false,
          false,
          true,
          true,
          true,
          true,
          true,
          false,
          false,
          false,
        ],
        score: 500,
      );
      const stats = TriviaStatsSnapshot(
        totalGamesPlayed: 2,
        cumulativeScore: 900,
        alreadyUnlocked: {Achievement.firstGame},
      );

      expect(
        useCase(latestResult: brokenStreak, stats: stats),
        isNot(contains(Achievement.streakFive)),
      );
      expect(useCase(latestResult: validStreak, stats: stats), [
        Achievement.streakFive,
      ]);
    });

    test('desbloquea fiveGames, score1000 y score5000 sin repetir ya desbloqueados', () {
      final result = _gameResult(
        outcomes: [
          true,
          true,
          false,
          false,
          false,
          false,
          false,
          false,
          false,
          false,
        ],
        score: 300,
      );
      const stats = TriviaStatsSnapshot(
        totalGamesPlayed: 5,
        cumulativeScore: 5200,
        alreadyUnlocked: {Achievement.firstGame, Achievement.score1000},
      );

      final unlocked = useCase(latestResult: result, stats: stats);
      expect(unlocked, [Achievement.fiveGames, Achievement.score5000]);
    });
  });
}
