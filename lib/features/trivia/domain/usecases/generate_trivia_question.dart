import 'dart:math';

import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_question.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';

class GenerateTriviaQuestion {
  const GenerateTriviaQuestion({this.random});

  final Random? random;

  TriviaQuestion call({
    required List<TriviaCandidate> pool,
    required Set<int> usedPokemonIds,
  }) {
    final uniquePool = <int, TriviaCandidate>{
      for (final candidate in pool) candidate.pokemonId: candidate,
    }.values.toList();

    if (uniquePool.length < TriviaRules.optionsPerQuestion) {
      throw StateError(
        'Se necesitan al menos ${TriviaRules.optionsPerQuestion} Pokémon distintos para generar una pregunta.',
      );
    }

    final availableTargets = uniquePool
        .where((candidate) => !usedPokemonIds.contains(candidate.pokemonId))
        .toList();

    if (availableTargets.isEmpty) {
      throw StateError(
        'No quedan Pokémon sin usar en la partida para generar una nueva pregunta.',
      );
    }

    final rng = random ?? Random();
    final target = availableTargets[rng.nextInt(availableTargets.length)];

    final distractors =
        uniquePool
            .where((candidate) => candidate.pokemonId != target.pokemonId)
            .toList()
          ..shuffle(rng);

    final options = <TriviaCandidate>[
      target,
      ...distractors.take(TriviaRules.optionsPerQuestion - 1),
    ]..shuffle(rng);

    return TriviaQuestion(
      target: target,
      options: List<TriviaCandidate>.unmodifiable(options),
    );
  }
}
