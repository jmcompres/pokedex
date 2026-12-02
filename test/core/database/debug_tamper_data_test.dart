import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/debug_tamper_data.dart';

void main() {
  group('tamperDebugData (PA-16)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('devuelve 0 cuando no existen los registros de prueba', () async {
      final updated = await tamperDebugData(db);
      expect(updated, 0);
    });

    test('altera nombre de Bulbasaur, PS de Charmander, tipo Planta y nombre de Pikachu', () async {
      final now = DateTime(2026);
      await db
          .into(db.generationsTable)
          .insert(
            GenerationsTableCompanion.insert(
              id: const Value(1),
              name: 'generation-i',
            ),
          );
      await db
          .into(db.typesTable)
          .insert(
            TypesTableCompanion.insert(
              id: const Value(12),
              name: 'grass',
              nameEs: const Value('Planta'),
            ),
          );

      Future<void> seedPokemon(int id, String name, int hp) async {
        await db
            .into(db.speciesTable)
            .insert(
              SpeciesTableCompanion.insert(
                id: Value(id),
                name: name,
                generationId: 1,
                evolutionChainId: id,
              ),
            );
        await db
            .into(db.pokemonTable)
            .insert(
              PokemonTableCompanion.insert(
                id: Value(id),
                speciesId: id,
                name: name,
                isDefault: true,
                hp: hp,
                attack: 50,
                defense: 50,
                specialAttack: 50,
                specialDefense: 50,
                speed: 50,
                updatedAt: now,
              ),
            );
      }

      await seedPokemon(1, 'bulbasaur', 45);
      await seedPokemon(4, 'charmander', 39);
      await seedPokemon(25, 'pikachu', 35);

      final updated = await tamperDebugData(db);
      expect(updated, 6);

      final bulbasaur = await (db.select(
        db.pokemonTable,
      )..where((t) => t.id.equals(1))).getSingle();
      final bulbasaurSpecies = await (db.select(
        db.speciesTable,
      )..where((t) => t.id.equals(1))).getSingle();
      final charmander = await (db.select(
        db.pokemonTable,
      )..where((t) => t.id.equals(4))).getSingle();
      final pikachu = await (db.select(
        db.pokemonTable,
      )..where((t) => t.id.equals(25))).getSingle();
      final pikachuSpecies = await (db.select(
        db.speciesTable,
      )..where((t) => t.id.equals(25))).getSingle();
      final grassType = await (db.select(
        db.typesTable,
      )..where((t) => t.id.equals(12))).getSingle();

      expect(bulbasaur.name, 'alterado');
      expect(bulbasaurSpecies.name, 'alterado');
      expect(charmander.hp, 999);
      expect(grassType.name, 'alterado');
      expect(grassType.nameEs, 'Alterado');
      expect(pikachu.name, 'alterado');
      expect(pikachuSpecies.name, 'alterado');
    });
  });
}
