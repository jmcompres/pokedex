import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/core/sync/sync_resource_keys.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/trivia/data/datasources/local/trivia_dao.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';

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

    test('watchTopResults devuelve las 10 mejores partidas ordenadas por puntuación', () async {
      final baseDate = DateTime(2026, 11, 30, 10, 0);
      final scores = [
        500,
        1800,
        900,
        2400,
        1200,
        2100,
        300,
        1500,
        700,
        2500,
        1000,
        1950,
      ];

      for (var i = 0; i < scores.length; i++) {
        await dao.saveResultWithAnswers(
          result: TriviaResultsTableCompanion.insert(
            score: scores[i],
            correctAnswers: 7,
            totalQuestions: 10,
            playedAt: baseDate.add(Duration(minutes: i)),
          ),
          buildAnswers: (_) => const [],
        );
      }

      final top10 = await dao.watchTopResults().first;
      expect(top10, hasLength(10));
      expect(top10.map((r) => r.score).toList(), [
        2500,
        2400,
        2100,
        1950,
        1800,
        1500,
        1200,
        1000,
        900,
        700,
      ]);
    });

    test('insertUnlockedAchievements conserva la fecha original con insertOrIgnore', () async {
      final firstDate = DateTime(2026, 11, 29, 10, 0);
      final laterDate = DateTime(2026, 11, 30, 15, 0);

      await dao.insertUnlockedAchievements([
        AchievementsTableCompanion.insert(
          achievementKey: Achievement.firstGame.key,
          unlockedAt: firstDate,
        ),
      ]);
      await dao.insertUnlockedAchievements([
        AchievementsTableCompanion.insert(
          achievementKey: Achievement.firstGame.key,
          unlockedAt: laterDate,
        ),
      ]);

      final rows = await dao.getUnlockedAchievements();
      expect(rows, hasLength(1));
      expect(rows.first.unlockedAt, firstDate);
    });

    test('restaurar o resincronizar el catálogo no borra el ranking ni los logros (PS-11)', () async {
      final pokemonDao = PokemonDao(db);
      final playedAt = DateTime(2026, 11, 30, 14, 0);

      final resultId = await dao.saveResultWithAnswers(
        result: TriviaResultsTableCompanion.insert(
          score: 2200,
          correctAnswers: 10,
          totalQuestions: 10,
          playedAt: playedAt,
        ),
        buildAnswers: (id) => [
          for (var i = 1; i <= 10; i++)
            TriviaAnswersTableCompanion.insert(
              triviaResultId: id,
              pokemonId: i,
              correct: true,
            ),
        ],
      );
      await dao.insertUnlockedAchievements([
        AchievementsTableCompanion.insert(
          achievementKey: Achievement.firstGame.key,
          unlockedAt: playedAt,
        ),
        AchievementsTableCompanion.insert(
          achievementKey: Achievement.perfectScore.key,
          unlockedAt: playedAt,
        ),
      ]);

      // Simulamos una resincronización / restauración completa del catálogo.
      await pokemonDao.upsertReferenceData(
        const ReferenceData(
          generations: [
            GenerationsTableCompanion(
              id: Value(1),
              name: Value('generation-i'),
              mainRegion: Value('kanto'),
            ),
          ],
          types: [
            TypesTableCompanion(
              id: Value(13),
              name: Value('electric'),
              nameEs: Value('eléctrico'),
            ),
          ],
          versionGroups: [],
          eggGroups: [],
          typeEfficacy: [],
        ),
        progress: const SyncMetadataTableCompanion(
          resourceKey: Value(SyncResourceKeys.reference),
          status: Value(SyncStatusDb.completed),
        ),
      );
      await pokemonDao.upsertCatalogPage(
        CatalogPage(
          species: const [
            SpeciesTableCompanion(
              id: Value(25),
              name: Value('pikachu'),
              generationId: Value(1),
              evolutionChainId: Value(10),
            ),
          ],
          pokemon: [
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
              updatedAt: playedAt,
            ),
          ],
          pokemonTypes: const [
            PokemonTypesTableCompanion(
              pokemonId: Value(25),
              typeId: Value(13),
              slot: Value(1),
            ),
          ],
          forms: const [],
          formTypes: const [],
        ),
        progress: const SyncMetadataTableCompanion(
          resourceKey: Value(SyncResourceKeys.catalog),
          status: Value(SyncStatusDb.completed),
        ),
      );

      final ranking = await dao.watchTopResults().first;
      final answers = await db.select(db.triviaAnswersTable).get();
      final unlocked = await dao.getUnlockedAchievements();

      expect(ranking, hasLength(1));
      expect(ranking.first.id, resultId);
      expect(ranking.first.score, 2200);
      expect(answers, hasLength(10));
      expect(unlocked.map((u) => u.achievementKey).toSet(), {
        Achievement.firstGame.key,
        Achievement.perfectScore.key,
      });
    });
  });
}
