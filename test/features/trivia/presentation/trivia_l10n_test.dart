import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';
import 'package:pokedex/features/settings/presentation/providers/language_provider.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

class _ReactiveSettingsRepository implements SettingsRepository {
  final Map<String, String> _values = {};
  final _changes = StreamController<void>.broadcast();

  T _read<T>(Preference<T> preference) {
    final raw = _values[preference.key];
    return raw == null
        ? preference.defaultValue
        : (preference.decode(raw) ?? preference.defaultValue);
  }

  @override
  Stream<T> watch<T>(Preference<T> preference) {
    return Stream<T>.multi((controller) {
      controller.add(_read(preference));
      final sub = _changes.stream.listen((_) {
        controller.add(_read(preference));
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> set<T>(Preference<T> preference, T value) async {
    _values[preference.key] = preference.encode(value);
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

class _FakeTriviaRepository implements TriviaRepository {
  _FakeTriviaRepository(this.candidates);

  final List<TriviaCandidate> candidates;

  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async => candidates;

  @override
  Future<void> preloadImage(String url) async {}

  @override
  Future<int> saveGameResult(TriviaGameResult result) async => 1;

  @override
  Stream<List<TriviaRankingEntry>> watchTopRanking({int limit = 10}) =>
      Stream.value(const []);

  @override
  Stream<Map<Achievement, DateTime>> watchUnlockedAchievements() =>
      Stream.value(const {});

  @override
  Future<TriviaStatsSnapshot> getStatsSnapshot() async =>
      const TriviaStatsSnapshot(
        totalGamesPlayed: 0,
        cumulativeScore: 0,
        alreadyUnlocked: {},
      );

  @override
  Future<void> unlockAchievements(
    List<Achievement> achievements,
    DateTime unlockedAt,
  ) async {}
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
  group('TriviaScreen internacionalización es / en (PFL-29)', () {
    testWidgets('muestra la trivia completa en español con Locale(es)', (
      tester,
    ) async {
      final repo = _FakeTriviaRepository(_candidates(20));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            triviaRepositoryProvider.overrideWithValue(repo),
            serviceAvailabilityProvider.overrideWithValue(
              ServiceAvailability.offline,
            ),
            globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
            globalLastSyncProvider.overrideWithValue(null),
            triviaRankingProvider.overrideWith((ref) => Stream.value(const [])),
            unlockedAchievementsProvider.overrideWith(
              (ref) => Stream.value(const {}),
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

      expect(find.text('¿Quién es este Pokémon?'), findsOneWidget);
      expect(find.text('Comenzar partida'), findsOneWidget);
      expect(find.text('Jugar'), findsOneWidget);
      expect(find.text('Ranking'), findsOneWidget);
      expect(find.text('Logros'), findsOneWidget);

      await tester.tap(find.byKey(const Key('trivia_tab_achievements')));
      await tester.pumpAndSettle();

      expect(find.text('0 de 6 logros desbloqueados'), findsOneWidget);
      expect(find.text('Bloqueado'), findsWidgets);
      expect(
        find.text('Requisito: Completa 1 partida de trivia'),
        findsOneWidget,
      );
    });

    testWidgets('muestra la trivia completa en inglés con Locale(en)', (
      tester,
    ) async {
      final repo = _FakeTriviaRepository(_candidates(20));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            triviaRepositoryProvider.overrideWithValue(repo),
            serviceAvailabilityProvider.overrideWithValue(
              ServiceAvailability.offline,
            ),
            globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
            globalLastSyncProvider.overrideWithValue(null),
            triviaRankingProvider.overrideWith((ref) => Stream.value(const [])),
            unlockedAchievementsProvider.overrideWith(
              (ref) => Stream.value(const {}),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TriviaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Who's that Pokémon?"), findsOneWidget);
      expect(find.text('Start game'), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('Leaderboard'), findsOneWidget);
      expect(find.text('Achievements'), findsOneWidget);

      await tester.tap(find.byKey(const Key('trivia_tab_achievements')));
      await tester.pumpAndSettle();

      expect(find.text('0 of 6 achievements unlocked'), findsOneWidget);
      expect(find.text('Locked'), findsWidgets);
      expect(find.text('Requirement: Complete 1 trivia game'), findsOneWidget);
    });

    testWidgets(
      'cambiar Preferences.language traduce la trivia en vivo sin reiniciar la app',
      (tester) async {
        final repo = _FakeTriviaRepository(_candidates(20));
        final settingsRepo = _ReactiveSettingsRepository();
        addTearDown(settingsRepo.dispose);
        await settingsRepo.set(Preferences.language, AppLanguage.es);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              triviaRepositoryProvider.overrideWithValue(repo),
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                return MaterialApp(
                  locale: ref.watch(appLocaleProvider),
                  localizationsDelegates: appLocalizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const TriviaScreen(),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('¿Quién es este Pokémon?'), findsOneWidget);
        expect(find.text('Comenzar partida'), findsOneWidget);

        // Cambiamos a inglés en caliente sin recrear el árbol.
        await settingsRepo.set(Preferences.language, AppLanguage.en);
        await tester.pumpAndSettle();

        expect(find.text("Who's that Pokémon?"), findsOneWidget);
        expect(find.text('Start game'), findsOneWidget);
        expect(find.text('Leaderboard'), findsOneWidget);
        expect(find.text('Achievements'), findsOneWidget);
      },
    );
  });
}
