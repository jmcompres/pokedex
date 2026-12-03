import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/database_providers.dart';

/// Altera Bulbasaur (#1), PS de Charmander (#4), tipo Planta (#12) y Pikachu (#25) para PA-16.
Future<int> tamperDebugData(AppDatabase db) {
  return db.transaction(() async {
    final bulbasaur =
        await (db.update(db.pokemonTable)..where((t) => t.id.equals(1))).write(
          const PokemonTableCompanion(name: Value('alterado')),
        );
    final bulbasaurSpecies =
        await (db.update(db.speciesTable)..where((t) => t.id.equals(1))).write(
          const SpeciesTableCompanion(name: Value('alterado')),
        );
    final charmander =
        await (db.update(db.pokemonTable)..where((t) => t.id.equals(4))).write(
          const PokemonTableCompanion(hp: Value(999)),
        );
    final grassType =
        await (db.update(db.typesTable)..where((t) => t.id.equals(12))).write(
          const TypesTableCompanion(
            name: Value('alterado'),
            nameEs: Value('Alterado'),
          ),
        );
    final pikachu =
        await (db.update(db.pokemonTable)..where((t) => t.id.equals(25))).write(
          const PokemonTableCompanion(name: Value('alterado')),
        );
    final pikachuSpecies =
        await (db.update(db.speciesTable)..where((t) => t.id.equals(25))).write(
          const SpeciesTableCompanion(name: Value('alterado')),
        );

    return bulbasaur +
        bulbasaurSpecies +
        charmander +
        grassType +
        pikachu +
        pikachuSpecies;
  });
}

final debugTamperDataActionProvider = Provider<Future<int> Function()>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return () => tamperDebugData(db);
});
