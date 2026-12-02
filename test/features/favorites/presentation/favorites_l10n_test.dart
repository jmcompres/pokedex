import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_repository_provider.dart';
import 'package:pokedex/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';

import '../../../helpers/in_memory_favorites_repository.dart';

Pokemon _sample(int id, String name) => Pokemon(
  id: id,
  speciesId: id,
  name: name,
  speciesName: name,
  isDefault: true,
  types: const [PokemonType(id: 10, name: 'fire', nameEs: 'Fuego')],
  baseStats: const BaseStats(
    hp: 39,
    attack: 52,
    defense: 43,
    specialAttack: 60,
    specialDefense: 50,
    speed: 65,
  ),
  images: const PokemonImages(),
);

void main() {
  testWidgets(
    'PFL-39: favoritos en inglés muestra estado vacío y contador pluralizados',
    (tester) async {
      final repo = InMemoryFavoritesRepository(
        catalog: {1: _sample(1, 'bulbasaur'), 4: _sample(4, 'charmander')},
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
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FavoritesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('No favorites yet'), findsOneWidget);
      expect(find.text('Explore catalog'), findsOneWidget);

      await repo.toggle(1);
      await repo.toggle(4);
      await tester.pumpAndSettle();

      expect(find.text('2 favorites'), findsOneWidget);
    },
  );
}
