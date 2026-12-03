import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_repository_provider.dart';
import 'package:pokedex/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:pokedex/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';

import '../../../helpers/in_memory_favorites_repository.dart';

const _bulbasaur = Pokemon(
  id: 1,
  speciesId: 1,
  name: 'bulbasaur',
  speciesName: 'bulbasaur',
  isDefault: true,
  types: [PokemonType(id: 12, name: 'grass')],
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

Future<InMemoryFavoritesRepository> _pump(WidgetTester tester) async {
  final repo = InMemoryFavoritesRepository(catalog: {1: _bulbasaur});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        favoritesRepositoryProvider.overrideWithValue(repo),
        serviceAvailabilityProvider.overrideWithValue(
          ServiceAvailability.online,
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Row(
                children: [
                  FavoriteButton(pokemonId: 1),
                  FavoriteButton(pokemonId: 1),
                ],
              ),
              Expanded(child: FavoritesScreen()),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return repo;
}

void main() {
  testWidgets(
    'marcar en una vista cambia todos los corazones y la pantalla de favoritos',
    (tester) async {
      final repo = await _pump(tester);

      expect(find.bySemanticsLabel('Agregar a favoritos'), findsNWidgets(2));
      expect(find.text('Aún no tienes favoritos'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Agregar a favoritos').first);
      await tester.pumpAndSettle();

      expect(repo.toggleCalls, 1);
      expect(find.bySemanticsLabel('Quitar de favoritos'), findsNWidgets(3));
      expect(find.text('1 favorito'), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);
    },
  );

  testWidgets(
    'quitar desde la pantalla de favoritos actualiza las demás vistas',
    (tester) async {
      await _pump(tester);
      await tester.tap(find.bySemanticsLabel('Agregar a favoritos').first);
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Quitar de favoritos').last);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Agregar a favoritos'), findsNWidgets(2));
      expect(find.text('Aún no tienes favoritos'), findsOneWidget);
    },
  );

  testWidgets('el botón mide 48 × 48 dp', (tester) async {
    await _pump(tester);

    expect(tester.getSize(find.byType(IconButton).first), const Size(48, 48));
  });
}
