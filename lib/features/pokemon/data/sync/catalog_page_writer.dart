import 'package:flutter/foundation.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_diff.dart';

class CatalogPageWriter {
  CatalogPageWriter(this.pokemonDao);

  final PokemonDao pokemonDao;

  Future<List<String>> write(
    CatalogPage page, {
    SyncMetadataTableCompanion? progress,
  }) async {
    final ids = page.pokemon.map((p) => p.id.value).toList();
    final local = await pokemonDao.getCatalogRows(ids);

    final diffs = local.isEmpty
        ? const <String>[]
        : describeCatalogDiffs(
            local: local,
            remote: page,
            typeNames: await pokemonDao.getTypeNames(),
          );
    diffs.forEach(debugPrint);

    await pokemonDao.upsertCatalogPage(page, progress: progress);
    return diffs;
  }
}
