import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/trivia/data/datasources/local/trivia_dao.dart';

void main() {
  late AppDatabase db;
  late TriviaDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = TriviaDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('TriviaDao (PFL-27)', () {
    test('getDefaultPokemonForTrivia solo devuelve formas por defecto con alguna imagen', () async {
      await db
          .into(db.generationsTable)
          .insert(
            const GenerationsTableCompanion(
              id: Value(1),
              name: Value('generation-i'),
              mainRegion: Value('kanto'),
            ),
          );
      await db
          .into(db.speciesTable)
          .insert(
            const SpeciesTableCompanion(
              id: Value(25),
              name: Value('pikachu'),
              generationId: Value(1),
              evolutionChainId: Value(10),
            ),
          );
      await db
          .into(db.speciesTable)
          .insert(
            const SpeciesTableCompanion(
              id: Value(26),
              name: Value('raichu'),
              generationId: Value(1),
              evolutionChainId: Value(10),
            ),
          );

      final now = DateTime(2026, 11, 30);
      await db.batch((b) {
        b.insertAll(db.pokemonTable, [
          PokemonTableCompanion.insert(
            id: const Value(25),
            speciesId: 25,
            name: 'pikachu',
            isDefault: true,
            hp: 35,
            attack: 55,
            defense: 40,
            specialAttack: 50,
            specialDefense: 50,
            speed: 90,
            artworkUrl: const Value('https://example.com/25.png'),
            updatedAt: now,
          ),
          PokemonTableCompanion.insert(
            id: const Value(10025),
            speciesId: 25,
            name: 'pikachu-rock-star',
            isDefault: false,
            hp: 35,
            attack: 55,
            defense: 40,
            specialAttack: 50,
            specialDefense: 50,
            speed: 90,
            artworkUrl: const Value('https://example.com/10025.png'),
            updatedAt: now,
          ),
          PokemonTableCompanion.insert(
            id: const Value(26),
            speciesId: 26,
            name: 'raichu',
            isDefault: true,
            hp: 60,
            attack: 90,
            defense: 55,
            specialAttack: 90,
            specialDefense: 80,
            speed: 110,
            updatedAt: now,
          ),
        ]);
      });

      final rows = await dao.getDefaultPokemonForTrivia();
      expect(rows.map((r) => r.id), [25]);
    });

    test('saveResultWithAnswers guarda trivia_result y trivia_answer sin requerir FK a pokemon', () async {
      final playedAt = DateTime(2026, 11, 30, 12, 0);

      // No insertamos ningún Pokémon en la tabla pokemon para confirmar
      // que trivia_answer guarda historial sin llave foránea a pokemon.
      final resultId = await dao.saveResultWithAnswers(
        result: TriviaResultsTableCompanion.insert(
          score: 1850,
          correctAnswers: 8,
          totalQuestions: 10,
          playedAt: playedAt,
        ),
        buildAnswers: (id) => [
          for (var i = 1; i <= 10; i++)
            TriviaAnswersTableCompanion.insert(
              triviaResultId: id,
              pokemonId: 9000 + i,
              correct: i <= 8,
            ),
        ],
      );

      final results = await db.select(db.triviaResultsTable).get();
      final answers = await db.select(db.triviaAnswersTable).get();

      expect(results, hasLength(1));
      expect(results.first.id, resultId);
      expect(results.first.score, 1850);
      expect(results.first.correctAnswers, 8);
      expect(results.first.totalQuestions, 10);

      expect(answers, hasLength(10));
      expect(answers.every((a) => a.triviaResultId == resultId), isTrue);
      expect(answers.where((a) => a.correct), hasLength(8));
    });
  });
}
