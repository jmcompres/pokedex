import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/debug_table_counts.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/sync/retry_policy.dart';
import 'package:pokedex/core/sync/sync_metadata_dao.dart';
import 'package:pokedex/core/utils/result.dart';
import 'package:pokedex/features/favorites/data/datasources/local/favorites_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_detail_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_detail_dtos.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_dtos.dart';
import 'package:pokedex/features/pokemon/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_verifier.dart';
import 'package:pokedex/features/pokemon/data/sync/detail_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';

class _ControlledPokeApi implements PokemonRemoteDataSource {
  int? failOnceAtOffset;
  final requestedPages = <int>[];

  @override
  Future<ReferenceDataDto> fetchReferenceData() async {
    return const ReferenceDataDto(
      types: [TypeDto(id: 1, name: 'normal')],
      typeEfficacy: [],
      generations: [GenerationDto(id: 1, name: 'generation-i')],
      versionGroups: [],
      eggGroups: [],
    );
  }

  @override
  Future<int> fetchPokemonCount() async => 120;

  @override
  Future<List<PokemonDto>> fetchPokemonPage({
    int limit = PokemonRemoteDataSource.defaultPageSize,
    required int offset,
  }) async {
    requestedPages.add(offset);
    if (offset == failOnceAtOffset) {
      failOnceAtOffset = null;
      throw const NetworkFailure(debugMessage: 'Corte de red simulado (PA-09)');
    }
    return [
      for (var id = offset + 1; id <= min(offset + limit, 120); id++)
        PokemonDto(
          id: id,
          name: 'pokemon-$id',
          isDefault: true,
          species: SpeciesDto(id: id, name: 'species-$id', generationId: 1),
          forms: [
            PokemonFormDto(
              id: id,
              name: 'pokemon-$id',
              isDefault: true,
              isMega: false,
              isBattleOnly: false,
            ),
          ],
          types: const [PokemonTypeSlotDto(slot: 1, typeId: 1)],
          sprites: const PokemonSpritesDto(),
          stats: [
            for (final stat in PokemonDto.requiredStats)
              PokemonStatDto(baseStat: 50, name: stat),
          ],
        ),
    ];
  }

  @override
  Future<PokemonDetailDto> fetchPokemonDetail(int pokemonId) {
    throw UnimplementedError();
  }

  @override
  Future<PokemonDto> fetchPokemonById(int pokemonId) {
    throw UnimplementedError();
  }
}

({
  AppDatabase db,
  _ControlledPokeApi remote,
  CatalogSyncCoordinator coordinator,
  PokemonRepositoryImpl repository,
  FavoritesDao favoritesDao,
})
_createIntegrationStack() {
  final db = AppDatabase(NativeDatabase.memory());
  final remote = _ControlledPokeApi();
  final pokemonDao = PokemonDao(db);
  final detailDao = PokemonDetailDao(db);
  final syncMetadataDao = SyncMetadataDao(db);
  final favoritesDao = FavoritesDao(db);
  final coordinator = CatalogSyncCoordinator(
    remote: remote,
    pokemonDao: pokemonDao,
    syncMetadataDao: syncMetadataDao,
    retryPolicy: const RetryPolicy(
      maxAttempts: 1,
      initialDelay: Duration.zero,
      maxDelay: Duration.zero,
      jitterRatio: 0,
    ),
  );
  final detailCoordinator = DetailSyncCoordinator(
    remote: remote,
    detailDao: detailDao,
    syncMetadataDao: syncMetadataDao,
  );
  final verifier = CatalogVerifier(
    remote: remote,
    pokemonDao: pokemonDao,
    syncMetadataDao: syncMetadataDao,
    detailCoordinator: detailCoordinator,
    isServiceAvailable: () => true,
    isCatalogSyncRunning: () => coordinator.isRunning,
  );
  final repository = PokemonRepositoryImpl(
    pokemonDao: pokemonDao,
    syncMetadataDao: syncMetadataDao,
    coordinator: coordinator,
    detailDao: detailDao,
    detailCoordinator: detailCoordinator,
    verifier: verifier,
  );
  return (
    db: db,
    remote: remote,
    coordinator: coordinator,
    repository: repository,
    favoritesDao: favoritesDao,
  );
}

void main() {
  group('Integración repositorio + coordinador + Drift (PFL-34)', () {
    test('PA-09: interrupción a mitad de sincronización conserva lotes parciales y reanuda sin duplicar', () async {
      final stack = _createIntegrationStack();
      addTearDown(() async {
        await stack.coordinator.dispose();
        await stack.db.close();
      });

      stack.remote.failOnceAtOffset = 50;

      final firstAttempt = await stack.repository.refreshCatalog();
      expect(firstAttempt, isA<Err<void, Failure>>());

      final partialItems = await stack.repository
          .watchCatalog(const CatalogQuery())
          .first;
      expect(partialItems.length, 50);

      final partialProgress = await stack.repository
          .watchCatalogSyncProgress()
          .first;
      expect(partialProgress, (synced: 50, total: 120));

      // Reanuda desde el último offset guardado (50) sin volver a bajar la página 0.
      stack.remote.requestedPages.clear();
      final resumeAttempt = await stack.coordinator.syncCatalog();
      expect(resumeAttempt, isA<Ok<void, Failure>>());
      expect(stack.remote.requestedPages, [50, 100]);

      final allItems = await stack.repository
          .watchCatalog(const CatalogQuery())
          .first;
      expect(allItems.length, 120);
      expect(allItems.map((p) => p.id).toSet().length, 120);
      expect(await stack.repository.watchCatalogSyncProgress().first, isNull);
    });

    test('PA-13: tres sincronizaciones completas seguidas mantienen conteo idéntico por tabla y conservan favoritos', () async {
      final stack = _createIntegrationStack();
      addTearDown(() async {
        await stack.coordinator.dispose();
        await stack.db.close();
      });

      expect(await stack.repository.refreshCatalog(), isA<Ok<void, Failure>>());
      await stack.favoritesDao.toggle(1);
      final countsAfterSync1 = await queryDebugTableCounts(stack.db);

      expect(countsAfterSync1['pokemon'], 120);
      expect(countsAfterSync1['species'], 120);
      expect(countsAfterSync1['pokemon_type'], 120);
      expect(countsAfterSync1['type'], 1);
      expect(countsAfterSync1['generation'], 1);
      expect(countsAfterSync1['favorite'], 1);

      expect(await stack.repository.refreshCatalog(), isA<Ok<void, Failure>>());
      final countsAfterSync2 = await queryDebugTableCounts(stack.db);
      expect(countsAfterSync2, countsAfterSync1);

      expect(await stack.repository.refreshCatalog(), isA<Ok<void, Failure>>());
      final countsAfterSync3 = await queryDebugTableCounts(stack.db);
      expect(countsAfterSync3, countsAfterSync1);
    });
  });
}
