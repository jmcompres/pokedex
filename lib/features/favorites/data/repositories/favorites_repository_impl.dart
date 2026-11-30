import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:pokedex/features/favorites/data/datasources/local/favorites_dao.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/data/sync/detail_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({
    required this.dao,
    required this.detailCoordinator,
    required this.imageCache,
    required this.isServiceAvailable,
  });

  final FavoritesDao dao;
  final DetailSyncCoordinator detailCoordinator;
  final BaseCacheManager imageCache;
  final bool Function() isServiceAvailable;

  @override
  Stream<Set<int>> watchFavoriteIds() => dao.watchFavoriteIds().distinct(
    (previous, next) => setEquals(previous, next),
  );

  @override
  Stream<List<Pokemon>> watchFavorites() => dao
      .watchFavorites()
      .map((rows) => List<Pokemon>.unmodifiable(rows.map((r) => r.toEntity())))
      .distinct((previous, next) => listEquals(previous, next));

  @override
  Future<bool> toggle(int pokemonId) async {
    final stopwatch = Stopwatch()..start();
    final isFavorite = await dao.toggle(pokemonId);
    stopwatch.stop();

    if (kDebugMode) {
      debugPrint(
        '[Favoritos] #$pokemonId ${isFavorite ? 'agregado' : 'quitado'} '
        'en ${stopwatch.elapsedMilliseconds} ms',
      );
    }

    if (isFavorite) unawaited(_prepareOffline(pokemonId));
    return isFavorite;
  }

  Future<void> _prepareOffline(int pokemonId) async {
    if (!isServiceAvailable()) return;
    try {
      await detailCoordinator.syncDetail(pokemonId);

      final images = (await dao.getPokemon(pokemonId))?.toImages();
      for (final url in [images?.preferredUrl, images?.preferredShinyUrl]) {
        if (url != null) await imageCache.getSingleFile(url);
      }
    } on Exception catch (error) {
      debugPrint('[Favoritos] no se pudo preparar #$pokemonId offline: $error');
    }
  }
}
