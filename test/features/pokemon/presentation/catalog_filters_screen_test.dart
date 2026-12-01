import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/features/favorites/data/favorites_data_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/generation_option.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_catalog_screen.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_list_tile.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

import '../../../helpers/fake_pokemon_repository.dart';
import '../../../helpers/in_memory_favorites_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  final Map<String, String> _values = {};

  @override
  Stream<T> watch<T>(Preference<T> preference) {
    final raw = _values[preference.key];
    final decoded = raw == null
        ? preference.defaultValue
        : (preference.decode(raw) ?? preference.defaultValue);
    return Stream<T>.value(decoded);
  }

  @override
  Future<void> set<T>(Preference<T> preference, T value) async {
    _values[preference.key] = preference.encode(value);
  }
}

const _fireType = PokemonType(id: 10, name: 'fire', nameEs: 'fuego');
const _flyingType = PokemonType(id: 3, name: 'flying', nameEs: 'volador');
const _waterType = PokemonType(id: 11, name: 'water', nameEs: 'agua');

const _gen1 = GenerationOption(
  id: 1,
  name: 'generation-i',
  mainRegion: 'kanto',
);
const _gen4 = GenerationOption(
  id: 4,
  name: 'generation-iv',
  mainRegion: 'sinnoh',
);

const _charmander = Pokemon(
  id: 4,
  speciesId: 4,
  name: 'charmander',
  speciesName: 'charmander',
  isDefault: true,
  types: [_fireType],
  baseStats: BaseStats(
    hp: 39,
    attack: 52,
    defense: 43,
    specialAttack: 60,
    specialDefense: 50,
    speed: 65,
  ),
  images: PokemonImages(),
);

const _charizard = Pokemon(
  id: 6,
  speciesId: 6,
  name: 'charizard',
  speciesName: 'charizard',
  isDefault: true,
  types: [_fireType, _flyingType],
  baseStats: BaseStats(
    hp: 78,
    attack: 84,
    defense: 78,
    specialAttack: 109,
    specialDefense: 85,
    speed: 100,
  ),
  images: PokemonImages(),
);

const _squirtle = Pokemon(
  id: 7,
  speciesId: 7,
  name: 'squirtle',
  speciesName: 'squirtle',
  isDefault: true,
  types: [_waterType],
  baseStats: BaseStats(
    hp: 44,
    attack: 48,
    defense: 65,
    specialAttack: 50,
    specialDefense: 64,
    speed: 43,
  ),
  images: PokemonImages(),
);

const _chimchar = Pokemon(
  id: 390,
  speciesId: 390,
  name: 'chimchar',
  speciesName: 'chimchar',
  isDefault: true,
  types: [_fireType],
  baseStats: BaseStats(
    hp: 44,
    attack: 58,
    defense: 44,
    specialAttack: 58,
    specialDefense: 44,
    speed: 61,
  ),
  images: PokemonImages(),
);

const _allSamplePokemon = [_charmander, _charizard, _squirtle, _chimchar];

Future<({FakePokemonRepository repo, ProviderContainer container})> _pumpScreen(
  WidgetTester tester,
) async {
  final fakeRepo = FakePokemonRepository()
    ..pokemonGenerations = const {4: 1, 6: 1, 7: 1, 390: 4};
  addTearDown(fakeRepo.dispose);

  final fakeSettings = _FakeSettingsRepository();

  final container = createBootstrapContainer(
    additionalOverrides: [
      pokemonRepositoryImplProvider.overrideWithValue(fakeRepo),
      settingsRepositoryImplProvider.overrideWithValue(fakeSettings),
      catalogSearchDebounceProvider.overrideWithValue(
        const Duration(milliseconds: 20),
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
      child: const MaterialApp(home: PokemonCatalogScreen()),
    ),
  );

  fakeRepo.emitSyncStatus(const SyncCompleted());
  fakeRepo.emitTypes(const [_fireType, _flyingType, _waterType]);
  fakeRepo.emitGenerations(const [_gen1, _gen4]);
  fakeRepo.emitCatalog(_allSamplePokemon);
  await tester.pumpAndSettle();

  return (repo: fakeRepo, container: container);
}

void main() {
  group('PokemonCatalogScreen filtros y búsqueda (PFL-26)', () {
    testWidgets(
      'PA-05: sin red busca "char", filtra Fuego + Gen 1 y ordena por total base',
      (tester) async {
        await _pumpScreen(tester);

        await tester.enterText(
          find.byKey(const Key('catalog_search_field')),
          'char',
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('catalog_filters_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilterChip, 'Fuego'));
        await tester.pump();
        await tester.tap(find.widgetWithText(FilterChip, 'Gen 1 · Kanto'));
        await tester.pump();
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('catalog_sort_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Total base (mayor a menor)'));
        await tester.pumpAndSettle();

        final tiles = tester
            .widgetList<PokemonListTile>(find.byType(PokemonListTile))
            .toList();
        expect(tiles.map((t) => t.pokemon.id), [6, 4]);
      },
    );

    testWidgets(
      'RF-FIL-05: muestra aviso de catálogo parcial cuando la descarga está incompleta',
      (tester) async {
        final env = await _pumpScreen(tester);

        env.repo.emitCatalogSyncProgress((synced: 50, total: 120));
        await tester.pumpAndSettle();

        expect(
          find.text('Catálogo parcial: 50 de 120 descargados'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'muestra estado Sin resultados y Limpiar filtros restaura la lista completa',
      (tester) async {
        await _pumpScreen(tester);

        await tester.enterText(
          find.byKey(const Key('catalog_search_field')),
          'zzzzz',
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        expect(find.text('SIN RESULTADOS'), findsOneWidget);
        final clearButton = find.byKey(
          const Key('catalog_clear_filters_button'),
        );
        expect(clearButton, findsOneWidget);

        await tester.ensureVisible(clearButton);
        await tester.pumpAndSettle();
        await tester.tap(clearButton);
        await tester.pumpAndSettle();

        expect(find.text('SIN RESULTADOS'), findsNothing);
        expect(find.byType(PokemonListTile), findsNWidgets(4));
      },
    );

    testWidgets(
      'PFL-37 (RF-CAT-03): escribir en búsqueda mantiene el foco y no desmonta CatalogFilterBar',
      (tester) async {
        await _pumpScreen(tester);

        final searchField = find.byKey(const Key('catalog_search_field'));
        final filterBar = find.byKey(const ValueKey('catalog_filter_bar'));

        await tester.tap(searchField);
        await tester.pump();

        EditableText editable() => tester.widget<EditableText>(
          find.descendant(of: searchField, matching: find.byType(EditableText)),
        );

        expect(editable().focusNode.hasFocus, isTrue);

        await tester.enterText(searchField, 'ch');
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        expect(filterBar, findsOneWidget);
        expect(editable().focusNode.hasFocus, isTrue);

        await tester.enterText(searchField, 'zzzzz');
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        expect(find.text('SIN RESULTADOS'), findsOneWidget);
        expect(filterBar, findsOneWidget);
        expect(editable().focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'PFL-37 (RF-FIL-05): durante sync parcial muestra un único CatalogPartialBanner con progreso lineal',
      (tester) async {
        final env = await _pumpScreen(tester);

        env.repo.emitSyncStatus(const SyncInProgress(synced: 50, total: 120));
        env.repo.emitCatalogSyncProgress((synced: 50, total: 120));
        await tester.pump();
        await tester.pump();

        expect(
          find.text('Catálogo parcial: 50 de 120 descargados'),
          findsOneWidget,
        );
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.text('Sincronizando catálogo'), findsNothing);
      },
    );
  });
}
