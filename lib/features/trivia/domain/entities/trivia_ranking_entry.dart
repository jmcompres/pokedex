import 'package:equatable/equatable.dart';

class TriviaRankingEntry extends Equatable {
  const TriviaRankingEntry({
    required this.id,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.playedAt,
  });

  final int id;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime playedAt;

  @override
  List<Object?> get props => [
    id,
    score,
    correctAnswers,
    totalQuestions,
    playedAt,
  ];
}
