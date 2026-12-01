import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/presentation/placeholder_view.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:pokedex/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_list_tile.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesListProvider);

    return PokedexScaffold(
      title: 'Favoritos',
      body: switch (favorites) {
        AsyncData(:final value) when value.isEmpty => PlaceholderView(
          icon: Icons.favorite_border,
          title: 'Aún no tienes favoritos',
          message: 'Toca el corazón de un Pokémon en el catálogo o en su detalle para guardarlo aquí. Tus favoritos se pueden ver sin conexión.',
          action: FilledButton.icon(
            onPressed: () => context.go(AppRoutes.catalog),
            icon: const Icon(Icons.catching_pokemon),
            label: const Text('Explorar el catálogo'),
          ),
        ),
        AsyncData(:final value) => _FavoritesList(pokemon: value),
        AsyncError() => const PlaceholderView(
          icon: Icons.error_outline,
          title: 'No se pudieron cargar los favoritos',
          message: 'Ocurrió un error al leer los datos guardados',
        ),
        _ => const Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando favoritos',
          ),
        ),
      },
    );
  }
}

class _FavoritesList extends StatelessWidget {
  const _FavoritesList({required this.pokemon});

  final List<Pokemon> pokemon;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 34),
      itemCount: pokemon.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _Heading(count: pokemon.length);

        final item = pokemon[index - 1];
        return Padding(
          key: ValueKey(item.id),
          padding: const EdgeInsets.only(bottom: 9),
          child: PokemonListTile(
            pokemon: item,
            heroTag: pokemonArtworkHeroTag(DetailOrigin.favorites, item.id),
            onTap: () {
              warmUpArtwork(context, item.images);
              context.go(AppRoutes.favoriteDetail(item.id), extra: item);
            },
            trailing: FavoriteButton(pokemonId: item.id),
          ),
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(
          count == 1 ? '1 favorito' : '$count favoritos',
          style: const TextStyle(
            color: Color(0xFF6D7688),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
