import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/trivia/data/trivia_data_providers.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';
import 'package:pokedex/features/trivia/presentation/screens/trivia_screen.dart';

class _FakeTriviaRepository implements TriviaRepository {
  _FakeTriviaRepository(this.candidates);

  final List<TriviaCandidate> candidates;
  final List<TriviaGameResult> savedResults = [];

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
            child: const MaterialApp(home: TriviaScreen()),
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
            child: const MaterialApp(home: TriviaScreen()),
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
  });
}
