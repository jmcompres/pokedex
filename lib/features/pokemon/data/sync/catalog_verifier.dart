import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/sync/sync_metadata_dao.dart';
import 'package:pokedex/core/sync/sync_resource_keys.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_remote_mappers.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_diff.dart';
import 'package:pokedex/features/pokemon/data/sync/detail_sync_coordinator.dart';

class CatalogVerifier {
  CatalogVerifier({
    required this.remote,
    required this.pokemonDao,
    required this.syncMetadataDao,
    required this.detailCoordinator,
    required this.isServiceAvailable,
    required this.isCatalogSyncRunning,
    this.onFailed,
    this.pageSize = 200,
    this.interval = const Duration(minutes: 2),
  });

  final PokemonRemoteDataSource remote;
  final PokemonDao pokemonDao;
  final SyncMetadataDao syncMetadataDao;
  final DetailSyncCoordinator detailCoordinator;
  final bool Function() isServiceAvailable;
  final bool Function() isCatalogSyncRunning;
  final Future<void> Function()? onFailed;
  final int pageSize;
  final Duration interval;

  //criterio para la pasado completa solamente
  static const _recentSyncWindow = Duration(minutes: 5);

  Timer? _timer;
  Future<void>? _running; //pasada completa o turno periódico en curso
  bool _disposed = false;

  Future<void> verifyPokemon(int pokemonId) async {
    if (!isServiceAvailable()) {
      await detailCoordinator.syncDetail(pokemonId);
      return;
    }

    await _guard('el Pokémon #$pokemonId', () async {
      final dto = await remote.fetchPokemonById(pokemonId);
      await _overwrite([dto].toCatalogPage());
    });
    await detailCoordinator.syncDetail(pokemonId, force: true);
  }

  Future<int?> _verifyPage(int offset, {int? cursorTotal}) async {
    int fetched = 0;

    final ok = await _guard(
      'los Pokémon desde la posición ${offset + 1}',
      () async {
        final dtos = await remote.fetchPokemonPage(
          limit: pageSize,
          offset: offset,
        );
        fetched = dtos.length;

        final progress = cursorTotal == null
            ? null
            : _cursor(_nextOffset(offset + fetched, cursorTotal), cursorTotal);

        if (dtos.isEmpty) {
          if (progress != null) await syncMetadataDao.save(progress);
          return;
        }
        await _overwrite(await dtos.toCatalogPageAsync(), progress: progress);
      },
    );
    return ok ? fetched : null;
  }

  int _nextOffset(int end, int total) => end >= total ? 0 : end;

  Future<void> verifyCatalog() async {
    final busy = _running;
    if (busy != null) await busy;
    return _running ??= _verifyCatalog().whenComplete(() {
      _running = null;
    });
  }

  Future<void> _verifyCatalog() async {
    if (_disposed || !isServiceAvailable() || isCatalogSyncRunning()) return;

    final catalogSyncMetadata = await syncMetadataDao.get(
      SyncResourceKeys.catalog,
    );
    final total = catalogSyncMetadata?.totalCount;
    if (catalogSyncMetadata?.status != SyncStatusDb.completed ||
        total == null) {
      return;
    }
    final last = catalogSyncMetadata!.lastSuccessAt;
    if (last != null && DateTime.now().difference(last) < _recentSyncWindow) {
      debugPrint(
        '[Verificación] el catálogo se acaba de descargar; no se verifica',
      );
      return;
    }

    debugPrint(
      '[Verificación] verificación completa del catálogo ($total Pokémon)',
    );
    await _guard('los datos de referencia', () async {
      final data = await remote.fetchReferenceData();
      await pokemonDao.upsertReferenceData(await data.toLocalAsync());
    });

    int offset = 0;
    while (offset < total) {
      if (_disposed || !isServiceAvailable()) return;
      final fetched = await _verifyPage(offset);
      if (fetched == null || fetched == 0) return; //al final se resetea a 0
      offset += fetched;
    }
  }

  Future<void> _overwrite(
    CatalogPage page, {
    SyncMetadataTableCompanion? progress,
  }) async {
    final ids = page.pokemon.map((p) => p.id.value).toList();
    final local = await pokemonDao.getCatalogRows(ids);
    final typeNames = await pokemonDao.getTypeNames();

    describeCatalogDiffs(
      local: local,
      remote: page,
      typeNames: typeNames,
    ).forEach(debugPrint);

    await pokemonDao.upsertCatalogPage(page, progress: progress);
  }

  Future<bool> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Failure catch (failure) {
      debugPrint(
        '[Verificación] no se pudo verificar $what (${failure.runtimeType})',
      );
      if (isServiceAvailable()) unawaited(onFailed?.call());
      return false;
    } on Exception catch (error) {
      debugPrint('[Verificación] no se pudo verificar $what: $error');
      return false;
    }
  }

  //periódico
  void start() {
    if (_disposed || _timer != null) return;
    _timer = Timer.periodic(interval, (_) => _onTick());
    debugPrint(
      '[Verificación] comprobación periódica cada ${interval.inSeconds} s',
    );
  }

  void _onTick() => unawaited(runTurn());

  @visibleForTesting
  Future<void> runTurn() {
    if (_disposed || _running != null) return Future.value();
    if (!isServiceAvailable() || isCatalogSyncRunning()) return Future.value();
    return _running = _verifyNextPage().whenComplete(() {
      _running = null;
    });
  }

  Future<void> _verifyNextPage() async {
    final catalog = await syncMetadataDao.get(SyncResourceKeys.catalog);
    final total = catalog?.totalCount;
    if (catalog?.status != SyncStatusDb.completed ||
        total == null ||
        total <= 0) {
      return; //por si la sincronización había fallado (reintentará) o si está en curso
    }

    final cursor = await syncMetadataDao.get(SyncResourceKeys.verification);
    var offset = cursor?.nextOffset ?? 0;
    if (offset >= total) offset = 0;

    debugPrint(
      '[Verificación] comprobando hasta $pageSize Pokémon desde la posición ${offset + 1} de $total',
    );
    final fetched = await _verifyPage(offset, cursorTotal: total);
    if (fetched != null) {
      final next = _nextOffset(offset + fetched, total);
      debugPrint(
        '[Verificación] próximo turno será desde la posición ${next + 1}',
      );
    }
  }

  SyncMetadataTableCompanion _cursor(int nextOffset, int total) {
    final now = DateTime.now();
    return SyncMetadataTableCompanion(
      resourceKey: const Value(SyncResourceKeys.verification),
      status: const Value(SyncStatusDb.completed),
      nextOffset: Value(nextOffset),
      totalCount: Value(total),
      lastAttemptAt: Value(now),
      lastSuccessAt: Value(now),
      lastError: const Value(null),
    );
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }
}
