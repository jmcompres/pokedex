import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/database/database_providers.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/favorites/data/datasources/local/favorites_dao.dart';
import 'package:pokedex/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';

final favoritesDaoProvider = Provider<FavoritesDao>(
  (ref) => FavoritesDao(ref.watch(appDatabaseProvider)),
);

final favoritesRepositoryImplProvider = Provider<FavoritesRepository>((ref) {
  final monitor = ref.watch(serviceAvailabilityMonitorProvider);
  final detailCoordinator = ref.watch(detailSyncCoordinatorProvider);
  return FavoritesRepositoryImpl(
    dao: ref.watch(favoritesDaoProvider),
    downloadDetail: (id) => detailCoordinator.syncDetail(id),
    precacheImage: (url) => PokemonImageCache.instance.getSingleFile(url),
    isServiceAvailable: () =>
        monitor.currentStatus == ServiceAvailability.online,
  );
});
