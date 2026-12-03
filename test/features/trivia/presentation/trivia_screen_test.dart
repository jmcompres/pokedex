import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_result_view.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

class _FakeTriviaRepository implements TriviaRepository {
  _FakeTriviaRepository(this.candidates);

  final List<TriviaCandidate> candidates;
  final List<TriviaGameResult> savedResults = [];
  final Map<Achievement, DateTime> unlockedAchievements = {};

  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async => candidates;

  @override
  Future<void> preloadImage(String url) async {}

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
  group('TriviaScreen (PFL-27)', () {
    testWidgets(
      'muestra mensaje explicativo con acción sugerida cuando hay datos insuficientes (PA-15)',
      (tester) async {
        final repo = _FakeTriviaRepository(_candidates(5));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              triviaRepositoryProvider.overrideWithValue(repo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TriviaScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('trivia_insufficient_title')),
          findsOneWidget,
        );
        expect(find.textContaining('5 / 20'), findsOneWidget);
        expect(
          find.byKey(const Key('trivia_go_to_catalog_button')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('trivia_retry_button')), findsOneWidget);
      },
    );

    testWidgets(
      'el temporizador no se reinicia al rotar la pantalla de portrait a landscape',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(450, 900);
        addTearDown(tester.view.reset);

        final repo = _FakeTriviaRepository(_candidates(20));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              triviaRepositoryProvider.overrideWithValue(repo),
              generateTriviaQuestionProvider.overrideWithValue(
                GenerateTriviaQuestion(random: Random(42)),
              ),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TriviaScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('trivia_start_button')));
        await tester.pump();

        expect(
          find.byKey(const Key('trivia_silhouette_filter')),
          findsOneWidget,
        );
        expect(find.text('15 s'), findsOneWidget);

        // Avanzamos 3 segundos de la pregunta actual.
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('12 s'), findsOneWidget);

        // Simulamos rotación del dispositivo (portrait -> landscape).
        tester.view.physicalSize = const Size(900, 450);
        await tester.pump();

        // El reloj debe seguir en 12 s (no reiniciarse a 15 s) y sin overflows.
        expect(find.text('12 s'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'muestra el aviso animado al desbloquear logros en TriviaResultView',
      (tester) async {
        final result = TriviaGameResult(
          score: 1400,
          correctAnswers: 8,
          totalQuestions: 10,
          totalElapsedSeconds: 50,
          playedAt: DateTime(2026, 11, 30, 15, 0),
          answers: const [],
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TriviaResultView(
                result: result,
                isSaving: false,
                newlyUnlockedAchievements: const [
                  Achievement.firstGame,
                  Achievement.score1000,
                ],
                onPlayAgain: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('achievement_unlock_banner')),
          findsOneWidget,
        );
        expect(find.text('¡2 logros desbloqueados!'), findsOneWidget);
        expect(find.text(Achievement.firstGame.title), findsOneWidget);
        expect(find.text(Achievement.score1000.title), findsOneWidget);
      },
    );

    testWidgets(
      'muestra ranking ordenado offline y logros bloqueados con candado y requisito escrito',
      (tester) async {
        final repo = _FakeTriviaRepository(
          _candidates(20),
        )..unlockedAchievements[Achievement.firstGame] = DateTime(2026, 11, 30);
        final rankingEntries = [
          TriviaRankingEntry(
            id: 1,
            score: 2100,
            correctAnswers: 9,
            totalQuestions: 10,
            playedAt: DateTime(2026, 11, 30, 12, 30),
          ),
          TriviaRankingEntry(
            id: 2,
            score: 1450,
            correctAnswers: 7,
            totalQuestions: 10,
            playedAt: DateTime(2026, 11, 29, 18, 15),
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              triviaRepositoryProvider.overrideWithValue(repo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
              triviaRankingProvider.overrideWith(
                (ref) => Stream.value(rankingEntries),
              ),
              unlockedAchievementsProvider.overrideWith(
                (ref) => Stream.value(repo.unlockedAchievements),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TriviaScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Pestaña Ranking (sin conexión).
        await tester.tap(find.byKey(const Key('trivia_tab_ranking')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('trivia_ranking_list')), findsOneWidget);
        expect(find.text('2.100 pts'), findsOneWidget);
        expect(find.text('1.450 pts'), findsOneWidget);

        // Pestaña Logros: verifica desbloqueado + bloqueado con requisito escrito y candado.
        await tester.tap(find.byKey(const Key('trivia_tab_achievements')));
        await tester.pumpAndSettle();

        expect(find.text('1 de 6 logros desbloqueados'), findsOneWidget);
        expect(find.text('Desbloqueado'), findsOneWidget);
        expect(find.text('Bloqueado'), findsWidgets);
        expect(find.byIcon(Icons.lock_outline), findsWidgets);
        expect(
          find.text('Requisito: ${Achievement.perfectScore.requirement}'),
          findsOneWidget,
        );
      },
    );
  });
}
