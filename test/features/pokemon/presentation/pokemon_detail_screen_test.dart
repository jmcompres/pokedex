import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

Future<void> _pumpScreen(WidgetTester tester, PokemonDetailState state) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pokemonDetailStateProvider(1).overrideWithValue(state),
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
      child: const MaterialApp(home: PokemonDetailScreen(pokemonId: 1)),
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
}
