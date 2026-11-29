import 'package:equatable/equatable.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';

class TriviaQuestion extends Equatable {
  const TriviaQuestion({
    required this.target,
    required this.options,
  });

  final TriviaCandidate target;
  final List<TriviaCandidate> options;

  @override
  List<Object?> get props => [target, options];
}
