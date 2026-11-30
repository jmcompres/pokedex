import 'dart:async';

import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

class InMemoryFavoritesRepository implements FavoritesRepository {
  InMemoryFavoritesRepository({Map<int, Pokemon> catalog = const {}})
    : _catalog = catalog;

  final Map<int, Pokemon> _catalog;

  final List<int> _ids = [];
  final _changes = StreamController<void>.broadcast();
  int toggleCalls = 0;

  @override
  Stream<Set<int>> watchFavoriteIds() async* {
    yield _ids.toSet();
    await for (final _ in _changes.stream) {
      yield _ids.toSet();
    }
  }

  @override
  Stream<List<Pokemon>> watchFavorites() async* {
    List<Pokemon> current() => [for (final id in _ids) ?_catalog[id]];
    yield current();
    await for (final _ in _changes.stream) {
      yield current();
    }
  }

  @override
  Future<bool> toggle(int pokemonId) async {
    toggleCalls++;
    final added = !_ids.remove(pokemonId);
    if (added) _ids.insert(0, pokemonId);
    _changes.add(null);
    return added;
  }
}
