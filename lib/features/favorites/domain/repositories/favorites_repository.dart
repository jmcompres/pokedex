import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

abstract interface class FavoritesRepository {
  Stream<Set<int>> watchFavoriteIds();
  Stream<List<Pokemon>> watchFavorites();
  Future<bool> toggle(int pokemonId);
}
