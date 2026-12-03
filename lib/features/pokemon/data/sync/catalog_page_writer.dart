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

    var diffs = const <String>[];
    if (local.isNotEmpty) {
      final typeNames = {
        ...await pokemonDao.getTypeNames(),
        for (final t in page.types)
          t.id.value: t.name.value, //remotos sobre locales
      };
      diffs = describeCatalogDiffs(
        local: local,
        remote: page,
        typeNames: typeNames,
      );
    }
    diffs.forEach(debugPrint);

    await pokemonDao.upsertCatalogPage(page, progress: progress);
    return diffs;
  }
}
