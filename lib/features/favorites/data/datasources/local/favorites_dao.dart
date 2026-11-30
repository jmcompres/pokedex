import 'package:drift/drift.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_table.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_types_table.dart';
import 'package:pokedex/core/database/tables/catalog/species_table.dart';
import 'package:pokedex/core/database/tables/catalog/types_table.dart';
import 'package:pokedex/core/database/tables/user/favorites_table.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(
  tables: [
    FavoritesTable,
    PokemonTable,
    SpeciesTable,
    PokemonTypesTable,
    TypesTable,
  ],
)
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.db);

  //esto es solo para saber si tienen que tener marcado el corazon en catalog o detalle
  Stream<Set<int>> watchFavoriteIds() {
    final query = selectOnly(favoritesTable)
      ..addColumns([favoritesTable.pokemonId]);
    return query
        .map((row) => row.read(favoritesTable.pokemonId)!)
        .watch()
        .map((ids) => ids.toSet());
  }

  //esto ya es para la pantalla entera de favoritos
  Stream<List<PokemonWithTypes>> watchFavorites() {
    final query =
        select(favoritesTable).join([
          innerJoin(
            pokemonTable,
            pokemonTable.id.equalsExp(favoritesTable.pokemonId),
          ),
          innerJoin(
            speciesTable,
            speciesTable.id.equalsExp(pokemonTable.speciesId),
          ),
          leftOuterJoin(
            pokemonTypesTable,
            pokemonTypesTable.pokemonId.equalsExp(pokemonTable.id),
          ),
          leftOuterJoin(
            typesTable,
            typesTable.id.equalsExp(pokemonTypesTable.typeId),
          ),
        ])..orderBy([
          OrderingTerm.desc(favoritesTable.createdAt),
          OrderingTerm.asc(pokemonTable.id),
          OrderingTerm.asc(pokemonTypesTable.slot),
        ]);

    return query.watch().map(
      (rows) => groupPokemonWithTypes(attachedDatabase, rows),
    );
  }

  Future<bool> toggle(int pokemonId) {
    return transaction(() async {
      final nRemoved = await (delete(
        favoritesTable,
      )..where((f) => f.pokemonId.equals(pokemonId))).go();
      if (nRemoved > 0) return false;

      await into(favoritesTable).insert(
        FavoritesTableCompanion.insert(
          pokemonId: Value(pokemonId),
          createdAt: Value(DateTime.now()),
        ),
      );
      return true;
    });
  }

  //para precargar imágenes
  Future<PokemonRow?> getPokemon(int pokemonId) {
    return (select(
      pokemonTable,
    )..where((p) => p.id.equals(pokemonId))).getSingleOrNull();
  }
}
