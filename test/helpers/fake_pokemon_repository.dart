import 'dart:async';

import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/sync/domain/last_sync.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/utils/result.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/generation_option.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';

class FakePokemonRepository implements PokemonRepository {
  final _catalog = StreamController<List<Pokemon>>.broadcast();
  final _syncStatus = StreamController<SyncStatus>.broadcast();
  final _lastSync = StreamController<LastSync?>.broadcast();
  final _detail = StreamController<PokemonDetail?>.broadcast();
  final _types = StreamController<List<PokemonType>>.broadcast();
  final _generations = StreamController<List<GenerationOption>>.broadcast();
  final _catalogSyncProgress =
      StreamController<({int synced, int total})?>.broadcast();
  final _typeChart = StreamController<TypeChart>.broadcast();

  Result<void, Failure> refreshResult = const Ok(null);
  Map<int, int> pokemonGenerations = const {};

  List<Pokemon>? _latestCatalog;
  List<PokemonType>? _latestTypes;
  List<GenerationOption>? _latestGenerations;

  int refreshCalls = 0;
  int refreshDetailCalls = 0;
  CatalogQuery? lastQuery;

  void emitCatalog(List<Pokemon> pokemon) {
    _latestCatalog = pokemon;
    _catalog.add(pokemon);
  }

  void emitSyncStatus(SyncStatus status) => _syncStatus.add(status);
  void emitLastSync(LastSync? lastSync) => _lastSync.add(lastSync);
  void emitDetail(PokemonDetail? detail) => _detail.add(detail);
  void emitTypeChart(TypeChart chart) => _typeChart.add(chart);

  void emitTypes(List<PokemonType> types) {
    _latestTypes = types;
    _types.add(types);
  }

  void emitGenerations(List<GenerationOption> generations) {
    _latestGenerations = generations;
    _generations.add(generations);
  }

  void emitCatalogSyncProgress(({int synced, int total})? progress) =>
      _catalogSyncProgress.add(progress);

  @override
  Stream<List<Pokemon>> watchCatalog([
    CatalogQuery query = const CatalogQuery(),
  ]) {
    lastQuery = query;
    return Stream.multi((controller) {
      final current = _latestCatalog;
      if (current != null) {
        controller.add(_applyQuery(current, query));
      }
      final sub = _catalog.stream.listen(
        (items) => controller.add(_applyQuery(items, query)),
      );
      controller.onCancel = sub.cancel;
    });
  }

  List<Pokemon> _applyQuery(List<Pokemon> items, CatalogQuery query) {
    final search = query.searchQuery.trim().toLowerCase();
    final filtered = items.where((pokemon) {
      if (search.isNotEmpty &&
          !pokemon.name.toLowerCase().contains(search) &&
          !pokemon.speciesName.toLowerCase().contains(search)) {
        return false;
      }
      if (query.typeIds.isNotEmpty &&
          !pokemon.types.any((type) => query.typeIds.contains(type.id))) {
        return false;
      }
      if (query.generationIds.isNotEmpty) {
        final generationId = pokemonGenerations[pokemon.id];
        if (generationId == null ||
            !query.generationIds.contains(generationId)) {
          return false;
        }
      }
      return true;
    }).toList();

    final multiplier = query.sortDirection == SortDirection.asc ? 1 : -1;
    filtered.sort((a, b) {
      final comparison = switch (query.sortField) {
        CatalogSortField.number => a.speciesId.compareTo(b.speciesId),
        CatalogSortField.name => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
        CatalogSortField.baseStatTotal => a.baseStats.total.compareTo(
          b.baseStats.total,
        ),
      };
      if (comparison != 0) return comparison * multiplier;
      return a.speciesId.compareTo(b.speciesId);
    });
    return filtered;
  }

  @override
  Future<Result<void, Failure>> refreshCatalog() async {
    refreshCalls++;
    return refreshResult;
  }

  @override
  Stream<SyncStatus> watchSyncStatus() => _syncStatus.stream;

  @override
  Stream<LastSync?> watchLastSync() => _lastSync.stream;

  @override
  Stream<List<PokemonType>> watchAvailableTypes() => Stream.multi((controller) {
    final current = _latestTypes;
    if (current != null) controller.add(current);
    final sub = _types.stream.listen(controller.add);
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<List<GenerationOption>> watchAvailableGenerations() =>
      Stream.multi((controller) {
        final current = _latestGenerations;
        if (current != null) controller.add(current);
        final sub = _generations.stream.listen(controller.add);
        controller.onCancel = sub.cancel;
      });

  @override
  Stream<({int synced, int total})?> watchCatalogSyncProgress() =>
      _catalogSyncProgress.stream;

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int pokemonId) => _detail.stream;

  @override
  Future<Result<void, Failure>> refreshPokemonDetail(int pokemonId) async {
    refreshDetailCalls++;
    return refreshResult;
  }

  @override
  Stream<TypeChart> watchTypeChart() => _typeChart.stream;

  Future<void> dispose() async {
    await _catalog.close();
    await _syncStatus.close();
    await _lastSync.close();
    await _detail.close();
    await _types.close();
    await _generations.close();
    await _catalogSyncProgress.close();
    await _typeChart.close();
  }
}
