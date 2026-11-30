import 'package:drift/drift.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/catalog/egg_groups_table.dart';
import 'package:pokedex/core/database/tables/catalog/generations_table.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_form_types_table.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_forms_table.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_table.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_types_table.dart';
import 'package:pokedex/core/database/tables/catalog/species_table.dart';
import 'package:pokedex/core/database/tables/catalog/type_efficacy_table.dart';
import 'package:pokedex/core/database/tables/catalog/types_table.dart';
import 'package:pokedex/core/database/tables/catalog/version_groups_table.dart';
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';

import 'catalog_local_models.dart';

part 'pokemon_dao.g.dart';

@DriftAccessor(
  tables: [
    GenerationsTable,
    SpeciesTable,
    PokemonFormTypesTable,
    PokemonFormsTable,
    PokemonTable,
    TypesTable,
    PokemonTypesTable,
    TypeEfficacyTable,
    VersionGroupsTable,
    EggGroupsTable,
    SyncMetadataTable,
  ],
)
class PokemonDao extends DatabaseAccessor<AppDatabase> with _$PokemonDaoMixin {
  PokemonDao(super.db);

  Stream<List<PokemonWithTypes>> watchCatalog([
    CatalogQuery filter = const CatalogQuery(),
  ]) {
    final query = _catalogJoin();

    final conditions = <Expression<bool>>[pokemonTable.isDefault.equals(true)];

    final normalizedSearch = filter.searchQuery.trim().toLowerCase();
    if (normalizedSearch.isNotEmpty) {
      final pattern = '%$normalizedSearch%';
      conditions.add(
        pokemonTable.name.lower().like(pattern) |
            speciesTable.name.lower().like(pattern),
      );
    }

    if (filter.generationIds.isNotEmpty) {
      conditions.add(speciesTable.generationId.isIn(filter.generationIds));
    }

    // Subconsulta EXISTS con alias para filtrar por cualquiera de los tipos
    // seleccionados (OR) sin perder los demás tipos del Pokémon en el join.
    if (filter.typeIds.isNotEmpty) {
      final ptFilter = alias(pokemonTypesTable, 'pt_filter');
      conditions.add(
        existsQuery(
          selectOnly(ptFilter)
            ..addColumns([ptFilter.pokemonId])
            ..where(
              ptFilter.pokemonId.equalsExp(pokemonTable.id) &
                  ptFilter.typeId.isIn(filter.typeIds),
            ),
        ),
      );
    }

    query.where(conditions.reduce((a, b) => a & b));

    final mode = filter.sortDirection == SortDirection.asc
        ? OrderingMode.asc
        : OrderingMode.desc;
    final primaryOrder = switch (filter.sortField) {
      CatalogSortField.number => OrderingTerm(
        expression: pokemonTable.speciesId,
        mode: mode,
      ),
      CatalogSortField.name => OrderingTerm(
        expression: pokemonTable.name.lower(),
        mode: mode,
      ),
      CatalogSortField.baseStatTotal => OrderingTerm(
        expression: pokemonTable.baseStatTotal,
        mode: mode,
      ),
    };

    query.orderBy([
      primaryOrder,
      OrderingTerm.asc(pokemonTable.speciesId),
      OrderingTerm.asc(pokemonTypesTable.slot),
    ]);

    return query.watch().map(_groupByPokemon);
  }

  Future<List<PokemonWithTypes>> getCatalogRows(List<int> pokemonIds) async {
    if (pokemonIds.isEmpty) return const [];

    final query = _catalogJoin()
      ..where(pokemonTable.id.isIn(pokemonIds))
      ..orderBy([
        OrderingTerm.asc(pokemonTable.id),
        OrderingTerm.asc(pokemonTypesTable.slot),
      ]);

    return _groupByPokemon(await query.get()); //.get es solo una vez
  }

  Stream<List<TypeRow>> watchTypes() {
    return (select(
      typesTable,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();
  }

  Stream<List<GenerationRow>> watchGenerations() {
    return (select(
      generationsTable,
    )..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();
  }

  Stream<TypeChartLocal> watchTypeChart() {
    final cambios = customSelect(
      'SELECT 1',
      readsFrom: {typesTable, typeEfficacyTable},
    );

    return cambios.watch().asyncMap(
      (_) async => (
        types: await (select(
          typesTable,
        )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
        efficacy: await select(typeEfficacyTable).get(),
      ),
    );
  }

  Future<void> upsertReferenceData(
    ReferenceData data, {
    SyncMetadataTableCompanion? progress,
  }) {
    return batch((b) {
      b.insertAllOnConflictUpdate(generationsTable, data.generations);
      b.insertAllOnConflictUpdate(typesTable, data.types);
      b.insertAllOnConflictUpdate(versionGroupsTable, data.versionGroups);
      b.insertAllOnConflictUpdate(eggGroupsTable, data.eggGroups);
      b.insertAllOnConflictUpdate(typeEfficacyTable, data.typeEfficacy);
      if (progress != null) {
        b.insertAllOnConflictUpdate(syncMetadataTable, [progress]);
      }
    });
  }

  Future<void> upsertCatalogPage(
    CatalogPage page, {
    SyncMetadataTableCompanion? progress,
  }) {
    final ids = page.pokemon.map((p) => p.id.value).toList();
    final formIds = page.forms.map((f) => f.id.value).toList();

    return batch((b) {
      b.insertAllOnConflictUpdate(speciesTable, page.species);
      b.insertAllOnConflictUpdate(pokemonTable, page.pokemon);
      b.deleteWhere(pokemonTypesTable, (t) => t.pokemonId.isIn(ids));
      b.insertAll(pokemonTypesTable, page.pokemonTypes);

      b.insertAllOnConflictUpdate(pokemonFormsTable, page.forms);
      b.deleteWhere(pokemonFormTypesTable, (t) => t.formId.isIn(formIds));
      b.insertAll(pokemonFormTypesTable, page.formTypes);

      if (progress != null) {
        b.insertAllOnConflictUpdate(syncMetadataTable, [progress]);
      }
    });
  }

  Future<Map<String, int>> countByTable() async {
    final tables = <TableInfo<Table, dynamic>>[
      generationsTable,
      typesTable,
      typeEfficacyTable,
      versionGroupsTable,
      eggGroupsTable,
      speciesTable,
      pokemonFormTypesTable,
      pokemonFormsTable,
      pokemonTable,
      pokemonTypesTable,
    ];
    return {
      for (final table in tables)
        table.actualTableName: await table.count().getSingle(),
    };
  }

  JoinedSelectStatement<HasResultSet, dynamic> _catalogJoin() {
    return select(pokemonTable).join([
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
    ]);
  }

  List<PokemonWithTypes> _groupByPokemon(List<TypedResult> rows) {
    final byId = <int, PokemonWithTypes>{};
    for (final row in rows) {
      final pokemon = row.readTable(pokemonTable);
      final species = row.readTable(speciesTable);
      final type = row.readTableOrNull(typesTable);
      final entry = byId.putIfAbsent(
        pokemon.id,
        () => PokemonWithTypes(pokemon, species, []),
      );
      if (type != null) entry.types.add(type);
    }
    return byId.values.toList();
  }

  Future<Map<int, String>> getTypeNames() async {
    final rows = await select(typesTable).get();
    return {for (final t in rows) t.id: t.name};
  }
}
