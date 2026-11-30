import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/sync/domain/last_sync.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_metadata_dao.dart';
import 'package:pokedex/core/sync/sync_resource_keys.dart';
import 'package:pokedex/core/utils/result.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_detail_dao.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_verifier.dart';
import 'package:pokedex/features/pokemon/data/sync/detail_sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/generation_option.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';

class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl({
    required this.pokemonDao,
    required this.syncMetadataDao,
    required this.coordinator,
    required this.detailDao,
    required this.detailCoordinator,
    required this.verifier,
  });

  final PokemonDao pokemonDao;
  final SyncMetadataDao syncMetadataDao;
  final CatalogSyncCoordinator coordinator;
  final PokemonDetailDao detailDao;
  final DetailSyncCoordinator detailCoordinator;
  final CatalogVerifier verifier;
  final _sessionStart = DateTime.now();

  @override
  Stream<List<Pokemon>> watchCatalog([
    CatalogQuery query = const CatalogQuery(),
  ]) => pokemonDao
      .watchCatalog(query)
      .map(
        (rows) => List<Pokemon>.unmodifiable(rows.map((row) => row.toEntity())),
      )
      .distinct((previous, next) => listEquals(previous, next));

  @override
  Future<Result<void, Failure>> refreshCatalog() =>
      coordinator.syncCatalog(force: true);

  @override
  Stream<SyncStatus> watchSyncStatus() => coordinator.watchStatus();

  @override
  Stream<LastSync?> watchLastSync() =>
      syncMetadataDao.watch(SyncResourceKeys.catalog).map((meta) {
        final at = meta?.lastSuccessAt;
        if (at == null) return null;
        final origin = at.isBefore(_sessionStart)
            ? DataOrigin.local
            : DataOrigin.remote;
        return LastSync(at: at, origin: origin);
      });

  @override
  Stream<List<PokemonType>> watchAvailableTypes() => pokemonDao
      .watchTypes()
      .map((rows) => List.unmodifiable(rows.map((row) => row.toEntity())));

  @override
  Stream<List<GenerationOption>> watchAvailableGenerations() => pokemonDao
      .watchGenerations()
      .map((rows) => List.unmodifiable(rows.map((row) => row.toEntity())));

  @override
  Stream<({int synced, int total})?> watchCatalogSyncProgress() =>
      syncMetadataDao.watch(SyncResourceKeys.catalog).map((meta) {
        if (meta == null) return null;
        final total = meta.totalCount;
        if (total == null || total <= 0) return null;
        if (meta.status == SyncStatusDb.completed || meta.nextOffset >= total) {
          return null;
        }
        return (synced: meta.nextOffset, total: total);
      });

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int pokemonId) {
    //en este caso llamanos al sync porque no se había hecho antes (es ineficiente sincronizar todos los detalles, así que cuando se toque el pokemon lo hacemos por primera vez)
    unawaited(verifier.verifyPokemon(pokemonId));
    return detailDao
        .watchDetail(pokemonId)
        .map((local) => local?.toEntity())
        .distinct();
  }

  @override
  Future<Result<void, Failure>> refreshPokemonDetail(int pokemonId) =>
      detailCoordinator.syncDetail(pokemonId, force: true);

  @override
  Stream<TypeChart> watchTypeChart() =>
      pokemonDao.watchTypeChart().map((local) => local.toEntity());
}
