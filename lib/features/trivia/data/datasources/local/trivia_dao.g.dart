// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trivia_dao.dart';

// ignore_for_file: type=lint
mixin _$TriviaDaoMixin on DatabaseAccessor<AppDatabase> {
  $GenerationsTableTable get generationsTable =>
      attachedDatabase.generationsTable;
  $SpeciesTableTable get speciesTable => attachedDatabase.speciesTable;
  $PokemonTableTable get pokemonTable => attachedDatabase.pokemonTable;
  $TriviaResultsTableTable get triviaResultsTable =>
      attachedDatabase.triviaResultsTable;
  $TriviaAnswersTableTable get triviaAnswersTable =>
      attachedDatabase.triviaAnswersTable;
  $AchievementsTableTable get achievementsTable =>
      attachedDatabase.achievementsTable;
  TriviaDaoManager get managers => TriviaDaoManager(this);
}

class TriviaDaoManager {
  final _$TriviaDaoMixin _db;
  TriviaDaoManager(this._db);
  $$GenerationsTableTableTableManager get generationsTable =>
      $$GenerationsTableTableTableManager(
        _db.attachedDatabase,
        _db.generationsTable,
      );
  $$SpeciesTableTableTableManager get speciesTable =>
      $$SpeciesTableTableTableManager(_db.attachedDatabase, _db.speciesTable);
  $$PokemonTableTableTableManager get pokemonTable =>
      $$PokemonTableTableTableManager(_db.attachedDatabase, _db.pokemonTable);
  $$TriviaResultsTableTableTableManager get triviaResultsTable =>
      $$TriviaResultsTableTableTableManager(
        _db.attachedDatabase,
        _db.triviaResultsTable,
      );
  $$TriviaAnswersTableTableTableManager get triviaAnswersTable =>
      $$TriviaAnswersTableTableTableManager(
        _db.attachedDatabase,
        _db.triviaAnswersTable,
      );
  $$AchievementsTableTableTableManager get achievementsTable =>
      $$AchievementsTableTableTableManager(
        _db.attachedDatabase,
        _db.achievementsTable,
      );
}
