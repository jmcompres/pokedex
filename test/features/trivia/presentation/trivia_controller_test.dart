import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/database_providers.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/trivia/data/services/trivia_image_cache_service.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_answer_record.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

class _AlwaysCachedImageService implements TriviaImageCacheService {
  @override
  Future<bool> isCached(String url) async => true;

  @override
  Future<void> preload(String url) async {}
}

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
      expect(
        done.newlyUnlockedAchievements,
        containsAll([
          Achievement.firstGame,
          Achievement.perfectScore,
          Achievement.streakFive,
          Achievement.score1000,
        ]),
      );
    });

    test('ranking y logros desbloqueados persisten tras reiniciar el ProviderContainer', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final fakeCache = _AlwaysCachedImageService();
      final result = TriviaGameResult(
        score: 2100,
        correctAnswers: 10,
        totalQuestions: 10,
        totalElapsedSeconds: 40,
        playedAt: DateTime(2026, 11, 30, 16, 0),
        answers: [
          for (var i = 1; i <= 10; i++)
            TriviaAnswerRecord(
              pokemonId: i,
              selectedPokemonId: i,
              correct: true,
              pointsEarned: 210,
              elapsedSeconds: 4,
            ),
        ],
      );

      // Sesión 1: guardamos partida y desbloqueamos logros en SQLite real.
      final session1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          triviaImageCacheServiceProvider.overrideWithValue(fakeCache),
        ],
      );
      final repo1 = session1.read(triviaRepositoryProvider);
      await repo1.saveGameResult(result);
      final snapshot = await repo1.getStatsSnapshot();
      final newlyUnlocked = session1.read(evaluateAchievementsProvider)(
        latestResult: result,
        stats: snapshot,
      );
      await repo1.unlockAchievements(newlyUnlocked, result.playedAt);
      session1.dispose();

      // Sesión 2 (reinicio de app sobre la misma BD): siguen guardados.
      final session2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          triviaImageCacheServiceProvider.overrideWithValue(fakeCache),
        ],
      );
      addTearDown(session2.dispose);

      final rankingSub = session2.listen(triviaRankingProvider, (_, _) {});
      final unlockedSub = session2.listen(
        unlockedAchievementsProvider,
        (_, _) {},
      );
      addTearDown(rankingSub.close);
      addTearDown(unlockedSub.close);

      final ranking = await session2.read(triviaRankingProvider.future);
      final unlocked = await session2.read(unlockedAchievementsProvider.future);

      expect(ranking, hasLength(1));
      expect(ranking.first.score, 2100);
      expect(unlocked.containsKey(Achievement.firstGame), isTrue);
      expect(unlocked.containsKey(Achievement.perfectScore), isTrue);
      expect(unlocked.containsKey(Achievement.streakFive), isTrue);
      expect(unlocked.containsKey(Achievement.score1000), isTrue);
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
