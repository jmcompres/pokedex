// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_dao.dart';

// ignore_for_file: type=lint
mixin _$FavoritesDaoMixin on DatabaseAccessor<AppDatabase> {
  $GenerationsTableTable get generationsTable =>
      attachedDatabase.generationsTable;
  $SpeciesTableTable get speciesTable => attachedDatabase.speciesTable;
  $PokemonTableTable get pokemonTable => attachedDatabase.pokemonTable;
  $FavoritesTableTable get favoritesTable => attachedDatabase.favoritesTable;
  $TypesTableTable get typesTable => attachedDatabase.typesTable;
  $PokemonTypesTableTable get pokemonTypesTable =>
      attachedDatabase.pokemonTypesTable;
  FavoritesDaoManager get managers => FavoritesDaoManager(this);
}

class FavoritesDaoManager {
  final _$FavoritesDaoMixin _db;
  FavoritesDaoManager(this._db);
  $$GenerationsTableTableTableManager get generationsTable =>
      $$GenerationsTableTableTableManager(
        _db.attachedDatabase,
        _db.generationsTable,
      );
  $$SpeciesTableTableTableManager get speciesTable =>
      $$SpeciesTableTableTableManager(_db.attachedDatabase, _db.speciesTable);
  $$PokemonTableTableTableManager get pokemonTable =>
      $$PokemonTableTableTableManager(_db.attachedDatabase, _db.pokemonTable);
  $$FavoritesTableTableTableManager get favoritesTable =>
      $$FavoritesTableTableTableManager(
        _db.attachedDatabase,
        _db.favoritesTable,
      );
  $$TypesTableTableTableManager get typesTable =>
      $$TypesTableTableTableManager(_db.attachedDatabase, _db.typesTable);
  $$PokemonTypesTableTableTableManager get pokemonTypesTable =>
      $$PokemonTypesTableTableTableManager(
        _db.attachedDatabase,
        _db.pokemonTypesTable,
      );
}
