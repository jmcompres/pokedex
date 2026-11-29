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

abstract interface class PokemonRepository {
  Stream<List<Pokemon>> watchCatalog([
    CatalogQuery query = const CatalogQuery(),
  ]);
  Future<Result<void, Failure>> refreshCatalog();
  Stream<SyncStatus> watchSyncStatus();
  Stream<LastSync?> watchLastSync();
  Stream<List<PokemonType>> watchAvailableTypes();
  Stream<List<GenerationOption>> watchAvailableGenerations();
  Stream<({int synced, int total})?> watchCatalogSyncProgress();

  Stream<PokemonDetail?> watchPokemonDetail(int pokemonId);
  Future<Result<void, Failure>> refreshPokemonDetail(int pokemonId);

  Stream<TypeChart> watchTypeChart();
}
