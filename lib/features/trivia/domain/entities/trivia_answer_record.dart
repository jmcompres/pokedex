import 'package:equatable/equatable.dart';

class TriviaAnswerRecord extends Equatable {
  const TriviaAnswerRecord({
    required this.pokemonId,
    required this.selectedPokemonId,
    required this.correct,
    required this.pointsEarned,
    required this.elapsedSeconds,
  });

  final int pokemonId;
  final int? selectedPokemonId;
  final bool correct;
  final int pointsEarned;
  final int elapsedSeconds;

  @override
  List<Object?> get props => [
    pokemonId,
    selectedPokemonId,
    correct,
    pointsEarned,
    elapsedSeconds,
  ];
}
