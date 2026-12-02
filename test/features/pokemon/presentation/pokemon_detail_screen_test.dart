import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_repository_provider.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_moves_controller.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/features/pokemon/presentation/theme/type_colors.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/type_chip.dart';

import '../../../helpers/in_memory_favorites_repository.dart';

const _grass = PokemonType(id: 12, name: 'grass', nameEs: 'Planta');
const _poison = PokemonType(id: 4, name: 'poison', nameEs: 'Veneno');
const _fire = PokemonType(id: 10, name: 'fire', nameEs: 'Fuego');

const _bulbasaur = PokemonDetail(
  pokemon: Pokemon(
    id: 1,
    speciesId: 1,
    name: 'bulbasaur',
    speciesName: 'bulbasaur',
    isDefault: true,
    types: [_grass, _poison],
    baseStats: BaseStats(
      hp: 45,
      attack: 49,
      defense: 49,
      specialAttack: 65,
      specialDefense: 65,
      speed: 45,
    ),
    images: PokemonImages(),
  ),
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

Future<void> _pumpScreen(
  WidgetTester tester,
  PokemonDetailState state, {
  int pokemonId = 1,
  ThemeMode themeMode = ThemeMode.light,
  Pokemon? initialPokemon,
  Locale? locale,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: ValueKey('$pokemonId-${themeMode.name}-${locale?.languageCode}'),
      overrides: [
        pokemonDetailStateProvider(pokemonId).overrideWithValue(state),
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
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: locale == null
            ? null
            : appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: PokemonDetailScreen(
          key: ValueKey(pokemonId),
          pokemonId: pokemonId,
          origin: DetailOrigin.catalog,
          initialPokemon: initialPokemon,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('cargando: muestra el indicador', (tester) async {
    await _pumpScreen(tester, const DetailLoading());

    expect(find.bySemanticsLabel('Cargando Pokémon'), findsOneWidget);
  });

  testWidgets('cargado: identidad, stats, debilidades y metadatos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _pumpScreen(
      tester,
      DetailLoaded(
        _bulbasaur,
        matchups: TypeMatchups({
          2.0: [_fire],
          0.25: [_grass],
        }),
      ),
    );

    expect(find.text('Bulbasaur'), findsWidgets);
    expect(find.text('#0001'), findsOneWidget);
    expect(find.text('Total: 318'), findsOneWidget);
    expect(find.text('×2 Débil'), findsOneWidget);
    expect(find.text('×¼ Resiste mucho'), findsOneWidget);
    expect(find.text('0,7 m'), findsOneWidget);
    expect(find.text('6,9 kg'), findsOneWidget);
    expect(find.text('Pendiente de descarga'), findsNWidgets(4));
    expect(find.byIcon(Icons.catching_pokemon), findsOneWidget);
  });

  testWidgets('sin datos offline', (tester) async {
    await _pumpScreen(tester, const DetailUnavailable(offline: true));

    expect(find.text('Sin datos offline'), findsOneWidget);
  });

  testWidgets('error', (tester) async {
    await _pumpScreen(
      tester,
      const DetailError(CacheFailure(debugMessage: 'x')),
    );

    expect(find.text('No se pudo cargar el detalle'), findsOneWidget);
  });

  testWidgets(
    'PFL-32 (RF-CAT-06): muestra 2 columnas en pantalla ancha y 1 columna en móvil',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      tester.view.physicalSize = const Size(390, 844);
      await _pumpScreen(tester, const DetailLoaded(_bulbasaur));
      expect(find.byKey(const Key('detail_two_column_layout')), findsNothing);

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('detail_two_column_layout')), findsOneWidget);
    },
  );

  testWidgets(
    'PFL-32 (RF-CAT-07): aplica color dinámico distinto según el tipo principal en claro y oscuro',
    (tester) async {
      const charmander = PokemonDetail(
        pokemon: Pokemon(
          id: 4,
          speciesId: 4,
          name: 'charmander',
          speciesName: 'charmander',
          isDefault: true,
          types: [_fire],
          baseStats: BaseStats(
            hp: 39,
            attack: 52,
            defense: 43,
            specialAttack: 60,
            specialDefense: 50,
            speed: 65,
          ),
          images: PokemonImages(),
        ),
        height: 6,
        weight: 85,
        abilities: [],
        moves: [],
        evolutionChain: [],
        evolutions: [],
        eggGroups: [],
        varieties: [],
        versionGroups: [],
      );

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final brightness = mode == ThemeMode.dark
            ? Brightness.dark
            : Brightness.light;

        await _pumpScreen(
          tester,
          const DetailLoaded(_bulbasaur),
          pokemonId: 1,
          themeMode: mode,
        );
        final grassHeader = tester
            .widget<AppBar>(find.byType(AppBar))
            .backgroundColor;

        await _pumpScreen(
          tester,
          const DetailLoaded(charmander),
          pokemonId: 4,
          themeMode: mode,
        );
        final fireHeader = tester
            .widget<AppBar>(find.byType(AppBar))
            .backgroundColor;

        expect(grassHeader, isNot(fireHeader));
        expect(
          grassHeader,
          AppTheme.forTypeSeed(
            typeSeedColorOf('grass'),
            brightness: brightness,
          ).extension<PokedexPalette>()!.headerBackground,
        );
        expect(
          fireHeader,
          AppTheme.forTypeSeed(
            typeSeedColorOf('fire'),
            brightness: brightness,
          ).extension<PokedexPalette>()!.headerBackground,
        );
      }
    },
  );
  group('Hero y animaciones (RF-COM-02, RF-COM-03)', () {
    final tag = pokemonArtworkHeroTag(DetailOrigin.catalog, 1);
    Finder heroConTag() =>
        find.byWidgetPredicate((w) => w is Hero && w.tag == tag);

    testWidgets(
      'mientras carga, con el Pokémon del catálogo, ya está el Hero',
      (tester) async {
        await _pumpScreen(
          tester,
          const DetailLoading(),
          initialPokemon: _bulbasaur.pokemon,
        );

        expect(heroConTag(), findsOneWidget);
        expect(find.text('Bulbasaur'), findsWidgets); // título y cabecera
        expect(find.bySemanticsLabel('Cargando Pokémon'), findsOneWidget);
      },
    );

    testWidgets('mientras carga, sin el Pokémon del catálogo, no hay Hero', (
      tester,
    ) async {
      await _pumpScreen(tester, const DetailLoading());

      expect(find.byType(Hero), findsNothing);
    });

    testWidgets('la cabecera no se recrea cuando llegan los datos', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        const DetailLoading(),
        initialPokemon: _bulbasaur.pokemon,
      );
      final antes = tester.element(heroConTag());

      await _pumpScreen(
        tester,
        const DetailLoaded(_bulbasaur),
        initialPokemon: _bulbasaur.pokemon,
      );

      expect(tester.element(heroConTag()), same(antes));
      expect(find.text('Total: 318'), findsOneWidget);
    });

    testWidgets('los chips de tipo aparecen con animación', (tester) async {
      await _pumpScreen(tester, const DetailLoaded(_bulbasaur));
      Opacity opacidad() => tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byType(TypeChip).first,
              matching: find.byType(Opacity),
            )
            .first,
      );

      expect(opacidad().opacity, lessThan(1));
      await tester.pumpAndSettle();
      expect(opacidad().opacity, 1);
    });

    testWidgets('con animaciones reducidas: chips al instante y sin Hero', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await _pumpScreen(tester, const DetailLoaded(_bulbasaur));

      final opacidad = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byType(TypeChip).first,
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacidad.opacity, 1);
      expect(
        find.byWidgetPredicate((w) => w is HeroMode && !w.enabled),
        findsOneWidget,
      );
    });
  });

  testWidgets(
    'PFL-39: detalle en inglés traduce secciones, stats y debilidades',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _pumpScreen(
        tester,
        DetailLoaded(
          _bulbasaur,
          matchups: TypeMatchups({
            2.0: [_fire],
            0.25: [_grass],
          }),
        ),
        locale: const Locale('en'),
      );

      expect(find.text('Base stats'), findsOneWidget);
      expect(find.text('HP'), findsOneWidget);
      expect(find.text('Attack'), findsOneWidget);
      expect(find.text('Abilities'), findsOneWidget);
      expect(find.text('Weaknesses'), findsOneWidget);
      expect(find.text('×2 Weak'), findsOneWidget);
      expect(find.text('×¼ Strongly resists'), findsOneWidget);
      expect(find.text('Evolutions'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Height'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Egg groups'), findsOneWidget);
      expect(find.text('Moves'), findsOneWidget);
      expect(find.text('Pending download'), findsNWidgets(4));
    },
  );
}
