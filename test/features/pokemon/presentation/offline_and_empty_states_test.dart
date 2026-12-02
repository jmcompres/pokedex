import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/favorites/data/favorites_data_providers.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_repository_provider.dart';
import 'package:pokedex/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_moves_controller.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_catalog_screen.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

import '../../../helpers/fake_pokemon_repository.dart';
import '../../../helpers/in_memory_favorites_repository.dart';
import '../../../helpers/in_memory_settings_repository.dart';

class _EmptyTriviaRepository implements TriviaRepository {
  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async => const [];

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

const _bulbasaur = Pokemon(
  id: 1,
  speciesId: 1,
  name: 'bulbasaur',
  speciesName: 'bulbasaur',
  isDefault: true,
  types: [PokemonType(id: 12, name: 'grass', nameEs: 'Planta')],
  baseStats: BaseStats(
    hp: 45,
    attack: 49,
    defense: 49,
    specialAttack: 65,
    specialDefense: 65,
    speed: 45,
  ),
  images: PokemonImages(),
);

const _bulbasaurDetail = PokemonDetail(
  pokemon: _bulbasaur,
  height: 7,
  weight: 69,
  abilities: [],
  moves: [],
  evolutionChain: [],
  evolutions: [],
  eggGroups: [],
  varieties: [],
  versionGroups: [],
);

void main() {
  group('Detalle y favoritos sin red (PA-03, PA-04, PA-06)', () {
    testWidgets(
      'PA-03 y PA-04: detalle sin red muestra Pokémon cacheado y aviso claro si no está guardado',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('detail_offline_loaded'),
            overrides: [
              pokemonDetailStateProvider(1)
                  .overrideWithValue(const DetailLoaded(_bulbasaurDetail)),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
              typeChartProvider.overrideWith(
                (ref) => Stream.value(const TypeChart(types: [], factors: {})),
              ),
              preferredVersionGroupProvider.overrideWith(
                (ref) => Stream.value(0),
              ),
              favoritesRepositoryProvider.overrideWithValue(
                InMemoryFavoritesRepository(),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PokemonDetailScreen(pokemonId: 1),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Offline'), findsOneWidget);
        expect(find.text('Bulbasaur'), findsWidgets);
        expect(find.text('Total: 318'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('detail_offline_missing'),
            overrides: [
              pokemonDetailStateProvider(999)
                  .overrideWithValue(const DetailUnavailable(offline: true)),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.offline,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
              typeChartProvider.overrideWith(
                (ref) => Stream.value(const TypeChart(types: [], factors: {})),
              ),
              preferredVersionGroupProvider.overrideWith(
                (ref) => Stream.value(0),
              ),
              favoritesRepositoryProvider.overrideWithValue(
                InMemoryFavoritesRepository(),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PokemonDetailScreen(pokemonId: 999),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Offline'), findsOneWidget);
        expect(find.text('Sin datos offline'), findsOneWidget);
      },
    );

    testWidgets(
      'PA-06: favoritos funciona sin red y permite quitar un favorito al instante',
      (tester) async {
        final favRepo = InMemoryFavoritesRepository(catalog: {1: _bulbasaur});
        await favRepo.toggle(1);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              favoritesRepositoryProvider.overrideWithValue(favRepo),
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
              home: FavoritesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Offline'), findsOneWidget);
        expect(find.text('1 favorito'), findsOneWidget);
        expect(find.text('Bulbasaur'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.favorite));
        await tester.pumpAndSettle();

        expect(find.text('Aún no tienes favoritos'), findsOneWidget);
      },
    );
  });

  group('Estados vacíos sin datos offline (PA-15)', () {
    testWidgets(
      'Catálogo, Favoritos y Trivia muestran mensajes explicativos sin errores',
      (tester) async {
        // 1. Catálogo vacío sin conexión
        final fakeRepo = FakePokemonRepository();
        addTearDown(fakeRepo.dispose);
        final container = createBootstrapContainer(
          additionalOverrides: [
            pokemonRepositoryImplProvider.overrideWithValue(fakeRepo),
            settingsRepositoryImplProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            catalogSyncStatusStreamProvider.overrideWith(
              (ref) => fakeRepo.watchSyncStatus(),
            ),
            catalogLastSyncStreamProvider.overrideWith(
              (ref) => fakeRepo.watchLastSync(),
            ),
            serviceAvailabilityProvider.overrideWithValue(
              ServiceAvailability.offline,
            ),
            favoritesRepositoryImplProvider.overrideWithValue(
              InMemoryFavoritesRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PokemonCatalogScreen(),
            ),
          ),
        );
        fakeRepo.emitCatalog(const []);
        fakeRepo.emitSyncStatus(const SyncFailed(NetworkFailure()));
        await tester.pump();
        await tester.pump();

        expect(
          find.text('Conéctate a Internet para descargar el catálogo'),
          findsOneWidget,
        );
        expect(find.text('Reintentar ahora'), findsOneWidget);

        // 2. Favoritos vacío sin conexión
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('empty_favorites'),
            overrides: [
              favoritesRepositoryProvider.overrideWithValue(
                InMemoryFavoritesRepository(),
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
              home: FavoritesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aún no tienes favoritos'), findsOneWidget);
        expect(find.text('Explorar el catálogo'), findsOneWidget);

        // 3. Trivia vacía sin conexión
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('empty_trivia'),
            overrides: [
              triviaRepositoryProvider.overrideWithValue(
                _EmptyTriviaRepository(),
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

        expect(find.text('Datos insuficientes para la trivia'), findsOneWidget);
        expect(find.text('Ir al catálogo'), findsOneWidget);
      },
    );
  });
}
