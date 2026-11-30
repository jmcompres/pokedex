import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';

List<TriviaCandidate> _buildPool(int count) => [
  for (var i = 1; i <= count; i++)
    TriviaCandidate(
      pokemonId: i,
      name: 'pokemon-$i',
      imageUrl: 'https://example.com/pokemon/$i.png',
    ),
];

void main() {
  group('GenerateTriviaQuestion (PFL-27)', () {
    test('genera 10 preguntas sin repetir el Pokémon objetivo y con 4 opciones distintas', () {
      final pool = _buildPool(20);
      final useCase = GenerateTriviaQuestion(random: Random(42));
      final usedIds = <int>{};

      for (var i = 0; i < TriviaRules.questionsPerGame; i++) {
        final question = useCase(pool: pool, usedPokemonIds: usedIds);

        expect(usedIds.contains(question.target.pokemonId), isFalse);
        usedIds.add(question.target.pokemonId);

        expect(question.options, hasLength(TriviaRules.optionsPerQuestion));
        final optionIds = question.options.map((o) => o.pokemonId).toSet();
        expect(optionIds, hasLength(TriviaRules.optionsPerQuestion));
        expect(optionIds.contains(question.target.pokemonId), isTrue);
      }

      expect(usedIds, hasLength(TriviaRules.questionsPerGame));
    });

    test('lanza StateError cuando hay menos de 4 Pokémon distintos', () {
      final useCase = GenerateTriviaQuestion(random: Random(7));

      expect(
        () => useCase(pool: _buildPool(3), usedPokemonIds: const {}),
        throwsStateError,
      );
    });

    test('lanza StateError cuando ya se usaron todos los Pokémon del pool', () {
      final pool = _buildPool(4);
      final useCase = GenerateTriviaQuestion(random: Random(7));

      expect(
        () => useCase(pool: pool, usedPokemonIds: {1, 2, 3, 4}),
        throwsStateError,
      );
    });
  });

  group('TriviaRules.calculatePoints (PFL-27)', () {
    test('calcula 100 pts base + 10 pts por segundo restante al acertar', () {
      expect(
        TriviaRules.calculatePoints(correct: true, remainingSeconds: 15),
        250,
      );
      expect(
        TriviaRules.calculatePoints(correct: true, remainingSeconds: 7),
        170,
      );
      expect(
        TriviaRules.calculatePoints(correct: true, remainingSeconds: 0),
        100,
      );
    });

    test('devuelve 0 puntos al fallar o agotar el tiempo', () {
      expect(
        TriviaRules.calculatePoints(correct: false, remainingSeconds: 12),
        0,
      );
      expect(
        TriviaRules.calculatePoints(correct: false, remainingSeconds: 0),
        0,
      );
    });

    test('acota segundos fuera de rango entre 0 y 15', () {
      expect(
        TriviaRules.calculatePoints(correct: true, remainingSeconds: 30),
        250,
      );
      expect(
        TriviaRules.calculatePoints(correct: true, remainingSeconds: -5),
        100,
      );
    });
  });
}
