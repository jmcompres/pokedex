import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/presentation/responsive/breakpoints.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/features/favorites/data/favorites_data_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_catalog_screen.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_list_tile.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';

import '../../../helpers/fake_pokemon_repository.dart';
import '../../../helpers/in_memory_favorites_repository.dart';
import '../../../helpers/in_memory_settings_repository.dart';

Pokemon _pokemon(int id) => Pokemon(
  id: id,
  speciesId: id,
  name: 'pokemon-$id',
  speciesName: 'pokemon-$id',
  isDefault: true,
  types: const [PokemonType(id: 12, name: 'grass', nameEs: 'Planta')],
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

Future<void> _pumpCatalog(
  WidgetTester tester, {
  required Size surfaceSize,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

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
      serviceAvailabilityProvider.overrideWithValue(ServiceAvailability.online),
      favoritesRepositoryImplProvider.overrideWithValue(
        InMemoryFavoritesRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: const PokemonCatalogScreen(),
      ),
    ),
  );

  fakeRepo.emitSyncStatus(const SyncCompleted());
  fakeRepo.emitCatalog([for (var i = 1; i <= 24; i++) _pokemon(i)]);
  await tester.pumpAndSettle();
}

void main() {
  group('Catálogo responsivo y rotación (PFL-32, RF-CAT-06)', () {
    test('catalogColumnsForWidth asigna de 1 a 4 columnas según ancho', () {
      expect(catalogColumnsForWidth(390), 1);
      expect(catalogColumnsForWidth(599), 1);
      expect(catalogColumnsForWidth(600), 2);
      expect(catalogColumnsForWidth(839), 2);
      expect(catalogColumnsForWidth(840), 3);
      expect(catalogColumnsForWidth(1199), 3);
      expect(catalogColumnsForWidth(1200), 4);
    });

    testWidgets('muestra lista en móvil vertical y cuadrícula en tablet', (
      tester,
    ) async {
      await _pumpCatalog(tester, surfaceSize: const Size(390, 844));
      expect(find.byType(SliverList), findsOneWidget);
      expect(find.byType(SliverGrid), findsNothing);
      final listTile = tester.widget<PokemonListTile>(
        find.byType(PokemonListTile).first,
      );
      expect(listTile.grid, isFalse);

      tester.view.physicalSize = const Size(900, 600);
      await tester.pumpAndSettle();

      expect(find.byType(SliverGrid), findsOneWidget);
      final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      final gridTile = tester.widget<PokemonListTile>(
        find.byType(PokemonListTile).first,
      );
      expect(gridTile.grid, isTrue);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      final wideGrid = tester.widget<SliverGrid>(find.byType(SliverGrid));
      final wideDelegate =
          wideGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(wideDelegate.crossAxisCount, 4);
    });

    testWidgets(
      'rotar el dispositivo conserva la posición de scroll en modo oscuro',
      (tester) async {
        await _pumpCatalog(
          tester,
          surfaceSize: const Size(390, 844),
          themeMode: ThemeMode.dark,
        );

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await tester.pumpAndSettle();

        final scrollableBefore = tester.state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(scrollableBefore.position.pixels, greaterThan(0));

        tester.view.physicalSize = const Size(844, 390);
        await tester.pumpAndSettle();

        final scrollableAfter = tester.state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(scrollableAfter.position.pixels, greaterThan(0));
        expect(find.byType(SliverGrid), findsOneWidget);
      },
    );
  });
}
