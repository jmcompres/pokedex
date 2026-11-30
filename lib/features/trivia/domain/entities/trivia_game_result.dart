import 'package:equatable/equatable.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_answer_record.dart';

class TriviaGameResult extends Equatable {
  const TriviaGameResult({
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.totalElapsedSeconds,
    required this.playedAt,
    required this.answers,
  });

  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final int totalElapsedSeconds;
  final DateTime playedAt;
  final List<TriviaAnswerRecord> answers;

  @override
  List<Object?> get props => [
    score,
    correctAnswers,
    totalQuestions,
    totalElapsedSeconds,
    playedAt,
    answers,
  ];
}
