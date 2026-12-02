import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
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
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_moves_controller.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_catalog_screen.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

import '../helpers/fake_pokemon_repository.dart';
import '../helpers/in_memory_favorites_repository.dart';
import '../helpers/in_memory_settings_repository.dart';

const _grass = PokemonType(id: 12, name: 'grass', nameEs: 'Planta');
const _poison = PokemonType(id: 4, name: 'poison', nameEs: 'Veneno');
const _fire = PokemonType(id: 10, name: 'fire', nameEs: 'Fuego');

Pokemon _pokemon(int id, String name, List<PokemonType> types) => Pokemon(
  id: id,
  speciesId: id,
  name: name,
  speciesName: name,
  isDefault: true,
  types: types,
  baseStats: const BaseStats(
    hp: 45,
    attack: 49,
    defense: 49,
    specialAttack: 65,
    specialDefense: 65,
    speed: 45,
  ),
  images: const PokemonImages(),
);

final _bulbasaur = _pokemon(1, 'bulbasaur', const [_grass, _poison]);
final _charmander = _pokemon(4, 'charmander', const [_fire]);
final _catalog = [_bulbasaur, _charmander];

PokemonDetail _detail() => PokemonDetail(
  pokemon: _bulbasaur,
  height: 7,
  weight: 69,
  abilities: const [],
  moves: const [],
  evolutionChain: const [],
  evolutions: const [],
  eggGroups: const [],
  varieties: const [],
  versionGroups: const [],
);

class _FakeTriviaRepository implements TriviaRepository {
  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async => [
    for (var i = 1; i <= 20; i++)
      TriviaCandidate(
        pokemonId: i,
        name: 'pokemon-$i',
        imageUrl: 'https://example.com/$i.png',
      ),
  ];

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

Widget _app(ThemeMode mode, Widget home) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: mode,
  home: home,
);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void _textScale200(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Future<void> _pumpCatalog(WidgetTester tester, ThemeMode mode) async {
  final repo = FakePokemonRepository();
  addTearDown(repo.dispose);
  final container = createBootstrapContainer(
    additionalOverrides: [
      pokemonRepositoryImplProvider.overrideWithValue(repo),
      settingsRepositoryImplProvider.overrideWithValue(
        InMemorySettingsRepository(),
      ),
      catalogSyncStatusStreamProvider.overrideWith(
        (ref) => repo.watchSyncStatus(),
      ),
      catalogLastSyncStreamProvider.overrideWith((ref) => repo.watchLastSync()),
      serviceAvailabilityProvider.overrideWithValue(ServiceAvailability.online),
      favoritesRepositoryImplProvider.overrideWithValue(
        InMemoryFavoritesRepository(),
      ),
      catalogSearchDebounceProvider.overrideWithValue(
        const Duration(milliseconds: 20),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _app(mode, const PokemonCatalogScreen()),
    ),
  );
  repo.emitSyncStatus(const SyncCompleted());
  repo.emitCatalog(_catalog);
  await tester.pumpAndSettle();
}

Future<void> _pumpDetail(WidgetTester tester, ThemeMode mode) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pokemonDetailStateProvider(1).overrideWithValue(
          DetailLoaded(
            _detail(),
            matchups: TypeMatchups({
              2.0: const [_fire],
              0.25: const [_grass],
            }),
          ),
        ),
        serviceAvailabilityProvider.overrideWithValue(
          ServiceAvailability.online,
        ),
        typeChartProvider.overrideWith(
          (ref) => Stream.value(const TypeChart(types: [], factors: {})),
        ),
        preferredVersionGroupProvider.overrideWith((ref) => Stream.value(0)),
        favoritesRepositoryProvider.overrideWithValue(
          InMemoryFavoritesRepository(),
        ),
      ],
      child: _app(
        mode,
        const PokemonDetailScreen(pokemonId: 1, origin: DetailOrigin.catalog),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _pumpFavorites(WidgetTester tester, ThemeMode mode) async {
  final repo = InMemoryFavoritesRepository(
    catalog: {1: _bulbasaur, 4: _charmander},
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        favoritesRepositoryProvider.overrideWithValue(repo),
        serviceAvailabilityProvider.overrideWithValue(
          ServiceAvailability.online,
        ),
        globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
        globalLastSyncProvider.overrideWithValue(null),
      ],
      child: _app(mode, const FavoritesScreen()),
    ),
  );
  await repo.toggle(1);
  await repo.toggle(4);
  await tester.pumpAndSettle();
}

Future<void> _pumpTrivia(WidgetTester tester, ThemeMode mode) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        triviaRepositoryProvider.overrideWithValue(_FakeTriviaRepository()),
        generateTriviaQuestionProvider.overrideWithValue(
          GenerateTriviaQuestion(random: Random(42)),
        ),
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
      child: _app(mode, const TriviaScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _startGame(WidgetTester tester) async {
  final start = find.byKey(const Key('trivia_start_button'));
  await tester.ensureVisible(start);
  await tester.pumpAndSettle();
  await tester.tap(start);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _finishGame(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(seconds: 16));
    await tester.pump(const Duration(seconds: 2));
  }
  await tester.pump();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    group('Pautas de accesibilidad, tema ${mode.name} (RNF-ACC-01 a 03)', () {
      testWidgets('catálogo', (tester) async {
        final handle = tester.ensureSemantics();
        _phone(tester);
        await _pumpCatalog(tester, mode);
        await _expectGuidelines(tester);
        handle.dispose();
      });

      testWidgets('detalle', (tester) async {
        final handle = tester.ensureSemantics();
        _phone(tester);
        await _pumpDetail(tester, mode);
        await _expectGuidelines(tester);
        handle.dispose();
      });

      testWidgets('favoritos', (tester) async {
        final handle = tester.ensureSemantics();
        _phone(tester);
        await _pumpFavorites(tester, mode);
        await _expectGuidelines(tester);
        handle.dispose();
      });

      testWidgets('trivia: inicio, ranking y logros', (tester) async {
        final handle = tester.ensureSemantics();
        _phone(tester);
        await _pumpTrivia(tester, mode);
        await _expectGuidelines(tester);

        await tester.tap(find.byKey(const Key('trivia_tab_ranking')));
        await tester.pumpAndSettle();
        await _expectGuidelines(tester);

        await tester.tap(find.byKey(const Key('trivia_tab_achievements')));
        await tester.pumpAndSettle();
        await _expectGuidelines(tester);
        handle.dispose();
      });

      testWidgets('trivia: partida en curso', (tester) async {
        final handle = tester.ensureSemantics();
        _phone(tester);
        await _pumpTrivia(tester, mode);
        await _startGame(tester);
        await _expectGuidelines(tester);
        handle.dispose();
      });
    });
  }

  group('Texto del sistema al 200 % (RNF-ACC-04)', () {
    testWidgets('catálogo', (tester) async {
      _phone(tester);
      _textScale200(tester);
      await _pumpCatalog(tester, ThemeMode.light);
      expect(tester.takeException(), isNull);
    });

    testWidgets('detalle', (tester) async {
      _phone(tester);
      _textScale200(tester);
      await _pumpDetail(tester, ThemeMode.light);
      expect(tester.takeException(), isNull);
    });

    testWidgets('favoritos', (tester) async {
      _phone(tester);
      _textScale200(tester);
      await _pumpFavorites(tester, ThemeMode.light);
      expect(tester.takeException(), isNull);
    });

    testWidgets('trivia: inicio, ranking, logros y partida', (tester) async {
      _phone(tester);
      _textScale200(tester);
      await _pumpTrivia(tester, ThemeMode.light);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('trivia_tab_ranking')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('trivia_tab_achievements')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('trivia_tab_play')));
      await tester.pumpAndSettle();
      await _startGame(tester);
      expect(tester.takeException(), isNull);

      await _finishGame(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Semántica de la trivia (RNF-ACC-01, RNF-ACC-05)', () {
    testWidgets('la pestaña elegida se anuncia como seleccionada', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      await _pumpTrivia(tester, ThemeMode.light);

      expect(
        tester.getSemantics(find.byKey(const Key('trivia_tab_play'))),
        isSemantics(label: 'Jugar', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.byKey(const Key('trivia_tab_ranking'))),
        isSemantics(label: 'Ranking', isButton: true, isSelected: false),
      );

      await tester.tap(find.byKey(const Key('trivia_tab_ranking')));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byKey(const Key('trivia_tab_ranking'))),
        isSemantics(label: 'Ranking', isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('la silueta no revela el nombre y el resultado se anuncia', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      await _pumpTrivia(tester, ThemeMode.light);
      await _startGame(tester);

      expect(
        find.bySemanticsLabel('Silueta de un Pokémon misterioso'),
        findsOneWidget,
      );

      final option = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('trivia_option_'),
      );
      await tester.tap(option.first);
      await tester.pump();

      expect(
        tester.getSemantics(find.byKey(const Key('trivia_feedback'))),
        isSemantics(isLiveRegion: true),
      );
      expect(
        find.bySemanticsLabel(RegExp('Respuesta correcta')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('^Imagen de ')), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      handle.dispose();
    });

    testWidgets('las estadísticas se leen con un decimal y en el idioma', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      await _pumpDetail(tester, ThemeMode.light);
      expect(
        find.bySemanticsLabel('PS: 45, 17,6 por ciento del máximo de 255'),
        findsOneWidget,
      );
      expect(find.text('17,6%'), findsNWidgets(2));
      handle.dispose();
    });

    testWidgets('el contador y el final de la partida se anuncian solos', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      await _pumpTrivia(tester, ThemeMode.light);
      await _startGame(tester);

      expect(
        tester.getSemantics(find.byKey(const Key('trivia_question_counter'))),
        isSemantics(isLiveRegion: true),
      );

      await _finishGame(tester);
      await tester.pump();

      expect(
        tester.getSemantics(find.byKey(const Key('trivia_result_title'))),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });
  });

  group('Semántica del detalle (RNF-ACC-01)', () {
    testWidgets('la ilustración se describe con el nombre del Pokémon', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      await _pumpDetail(tester, ThemeMode.light);

      expect(find.bySemanticsLabel('Ilustración de Bulbasaur'), findsOneWidget);
      handle.dispose();
    });
  });
}
