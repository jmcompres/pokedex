import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

class _FakeTriviaRepository implements TriviaRepository {
  _FakeTriviaRepository(this.candidates);

  final List<TriviaCandidate> candidates;
  bool? lastIsOnline;
  final List<String> preloadedUrls = [];
  final List<TriviaGameResult> savedResults = [];
  final Map<Achievement, DateTime> unlockedAchievements = {};

  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async {
    lastIsOnline = isOnline;
    return candidates;
  }

  @override
  Future<void> preloadImage(String url) async {
    preloadedUrls.add(url);
  }

  @override
  Future<int> saveGameResult(TriviaGameResult result) async {
    savedResults.add(result);
    return savedResults.length;
  }

  @override
  Stream<List<TriviaRankingEntry>> watchTopRanking({int limit = 10}) =>
      Stream.value(const []);

  @override
  Stream<Map<Achievement, DateTime>> watchUnlockedAchievements() =>
      Stream.value(Map.unmodifiable(unlockedAchievements));

  @override
  Future<TriviaStatsSnapshot> getStatsSnapshot() async => TriviaStatsSnapshot(
    totalGamesPlayed: savedResults.length,
    cumulativeScore: savedResults.fold<int>(0, (sum, r) => sum + r.score),
    alreadyUnlocked: unlockedAchievements.keys.toSet(),
  );

  @override
  Future<void> unlockAchievements(
    List<Achievement> achievements,
    DateTime unlockedAt,
  ) async {
    for (final achievement in achievements) {
      unlockedAchievements.putIfAbsent(achievement, () => unlockedAt);
    }
  }
}

List<TriviaCandidate> _candidates(int count) => [
  for (var i = 1; i <= count; i++)
    TriviaCandidate(
      pokemonId: i,
      name: 'pokemon-$i',
      imageUrl: 'https://example.com/$i.png',
    ),
];

void main() {
  group('TriviaController (PFL-27)', () {
    test(
      'emite TriviaInsufficientData cuando hay menos de 20 Pokémon',
      () async {
        final repo = _FakeTriviaRepository(_candidates(12));
        final container = ProviderContainer(
          overrides: [
            triviaRepositoryProvider.overrideWithValue(repo),
            serviceAvailabilityProvider.overrideWithValue(
              ServiceAvailability.offline,
            ),
          ],
        );
        addTearDown(container.dispose);

        container.read(triviaControllerProvider);
        await Future<void>.delayed(Duration.zero);

        final state = container.read(triviaControllerProvider);
        expect(state, isA<TriviaInsufficientData>());
        final insufficient = state as TriviaInsufficientData;
        expect(insufficient.availableCount, 12);
        expect(insufficient.requiredCount, TriviaRules.minEligiblePokemon);
        expect(insufficient.isOffline, isTrue);
        expect(repo.lastIsOnline, isFalse);
      },
    );

    test('permite jugar una partida completa de 10 preguntas offline y guarda el resultado (PA-11)', () async {
      final repo = _FakeTriviaRepository(_candidates(20));
      final container = ProviderContainer(
        overrides: [
          triviaRepositoryProvider.overrideWithValue(repo),
          generateTriviaQuestionProvider.overrideWithValue(
            GenerateTriviaQuestion(random: Random(42)),
          ),
          serviceAvailabilityProvider.overrideWithValue(
            ServiceAvailability.offline,
          ),
          triviaTickIntervalProvider.overrideWithValue(
            const Duration(hours: 1),
          ),
          triviaRevealDelayProvider.overrideWithValue(
            const Duration(milliseconds: 5),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(triviaControllerProvider);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(triviaControllerProvider), isA<TriviaReady>());

      final notifier = container.read(triviaControllerProvider.notifier);
      notifier.startGame();

      // Offline: no debe intentar precargar imágenes por red.
      expect(repo.preloadedUrls, isEmpty);

      for (var i = 0; i < TriviaRules.questionsPerGame; i++) {
        final current =
            container.read(triviaControllerProvider) as TriviaPlaying;
        expect(current.questionIndex, i);
        expect(current.isRevealed, isFalse);

        // Acertamos las 10 preguntas con 15s restantes -> 250 pts c/u.
        notifier.selectOption(current.question.target.pokemonId);

        final revealed =
            container.read(triviaControllerProvider) as TriviaPlaying;
        expect(revealed.isRevealed, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      final finished = container.read(triviaControllerProvider);
      expect(finished, isA<TriviaFinished>());
      final done = finished as TriviaFinished;
      expect(done.isSaving, isFalse);
      expect(done.result.correctAnswers, 10);
      expect(done.result.score, 2500);
      expect(done.result.answers, hasLength(10));
      expect(repo.savedResults, hasLength(1));
    });

    test('marca fallo con 0 puntos cuando se agotan los 15 s y precarga imágenes si hay red', () async {
      final repo = _FakeTriviaRepository(_candidates(20));
      final container = ProviderContainer(
        overrides: [
          triviaRepositoryProvider.overrideWithValue(repo),
          generateTriviaQuestionProvider.overrideWithValue(
            GenerateTriviaQuestion(random: Random(7)),
          ),
          serviceAvailabilityProvider.overrideWithValue(
            ServiceAvailability.online,
          ),
          triviaTickIntervalProvider.overrideWithValue(
            const Duration(milliseconds: 5),
          ),
          triviaRevealDelayProvider.overrideWithValue(const Duration(hours: 1)),
        ],
      );
      addTearDown(container.dispose);

      container.read(triviaControllerProvider);
      await Future<void>.delayed(Duration.zero);

      container.read(triviaControllerProvider.notifier).startGame();

      // Con red activa, precarga las siguientes 3 preguntas.
      expect(repo.preloadedUrls, hasLength(3));

      // Esperamos a que expiren los 15 ticks de 5 ms.
      await Future<void>.delayed(const Duration(milliseconds: 140));

      final state = container.read(triviaControllerProvider) as TriviaPlaying;
      expect(state.remainingSeconds, 0);
      expect(state.isRevealed, isTrue);
      expect(state.selectedOptionId, isNull);
      expect(state.score, 0);
      expect(state.correctCount, 0);
    });
  });
}
