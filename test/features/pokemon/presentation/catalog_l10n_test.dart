import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/features/favorites/data/favorites_data_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_catalog_screen.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';

import '../../../helpers/fake_pokemon_repository.dart';
import '../../../helpers/in_memory_favorites_repository.dart';
import '../../../helpers/in_memory_settings_repository.dart';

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

void main() {
  testWidgets(
    'PFL-39: catálogo en inglés (Locale en) y borde visible del buscador en modo oscuro',
    (tester) async {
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
            ServiceAvailability.online,
          ),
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
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const PokemonCatalogScreen(),
          ),
        ),
      );

      fakeRepo.emitSyncStatus(const SyncCompleted());
      fakeRepo.emitCatalog(const [_bulbasaur]);
      fakeRepo.emitCatalogSyncProgress((synced: 50, total: 120));
      await tester.pumpAndSettle();

      expect(find.text('NATIONAL POKÉDEX'), findsOneWidget);
      expect(find.text('Pokémon Catalog'), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
      expect(find.text('Number ↑'), findsOneWidget);
      expect(
        find.text('Partial catalog: 50 of 120 downloaded'),
        findsOneWidget,
      );

      final searchField = tester.widget<TextField>(
        find.byKey(const Key('catalog_search_field')),
      );
      expect(searchField.decoration?.hintText, 'Search Pokémon by name...');
      final enabledBorder =
          searchField.decoration?.enabledBorder as OutlineInputBorder?;
      expect(enabledBorder, isNotNull);
      expect(enabledBorder!.borderSide, isNot(BorderSide.none));

      await tester.enterText(
        find.byKey(const Key('catalog_search_field')),
        'zzzzz',
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('NO RESULTS'), findsOneWidget);
      expect(find.text('No Pokémon found'), findsOneWidget);
      expect(find.text('Clear filters'), findsOneWidget);
    },
  );
}
