import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_repository_provider.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

final favoriteIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavoriteIds(),
);

final isFavoriteProvider = Provider.autoDispose.family<bool, int>(
  (ref, pokemonId) => ref.watch(
    favoriteIdsProvider.select(
      (ids) => ids.value?.contains(pokemonId) ?? false,
    ),
  ),
);

final favoritesListProvider = StreamProvider<List<Pokemon>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavorites(),
);

Future<bool> toggleFavorite(WidgetRef ref, int pokemonId) =>
    ref.read(favoritesRepositoryProvider).toggle(pokemonId);
