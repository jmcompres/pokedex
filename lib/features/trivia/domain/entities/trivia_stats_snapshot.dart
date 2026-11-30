import 'package:equatable/equatable.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';

class TriviaStatsSnapshot extends Equatable {
  const TriviaStatsSnapshot({
    required this.totalGamesPlayed,
    required this.cumulativeScore,
    required this.alreadyUnlocked,
  });

  final int totalGamesPlayed;
  final int cumulativeScore;
  final Set<Achievement> alreadyUnlocked;

  @override
  List<Object?> get props => [
    totalGamesPlayed,
    cumulativeScore,
    alreadyUnlocked,
  ];
}
