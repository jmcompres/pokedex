import 'package:drift/drift.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_table.dart';
import 'package:pokedex/core/database/tables/user/achievements_table.dart';
import 'package:pokedex/core/database/tables/user/trivia_answers_table.dart';
import 'package:pokedex/core/database/tables/user/trivia_results_table.dart';

part 'trivia_dao.g.dart';

@DriftAccessor(
  tables: [
    PokemonTable,
    TriviaResultsTable,
    TriviaAnswersTable,
    AchievementsTable,
  ],
)
class TriviaDao extends DatabaseAccessor<AppDatabase> with _$TriviaDaoMixin {
  TriviaDao(super.db);

  Future<List<PokemonRow>> getDefaultPokemonForTrivia() {
    return (select(pokemonTable)
          ..where(
            (p) =>
                p.isDefault.equals(true) &
                (p.artworkUrl.isNotNull() | p.spriteUrl.isNotNull()),
          )
          ..orderBy([(p) => OrderingTerm.asc(p.speciesId)]))
        .get();
  }

  Future<int> saveResultWithAnswers({
    required TriviaResultsTableCompanion result,
    required List<TriviaAnswersTableCompanion> Function(int resultId)
    buildAnswers,
  }) {
    return transaction(() async {
      final resultId = await into(triviaResultsTable).insert(result);
      final answers = buildAnswers(resultId);
      if (answers.isNotEmpty) {
        await batch((b) => b.insertAll(triviaAnswersTable, answers));
      }
      return resultId;
    });
  }

  Stream<List<TriviaResultRow>> watchTopResults({int limit = 10}) {
    return (select(triviaResultsTable)
          ..orderBy([
            (r) => OrderingTerm.desc(r.score),
            (r) => OrderingTerm.desc(r.playedAt),
          ])
          ..limit(limit))
        .watch();
  }

  Stream<List<AchievementRow>> watchUnlockedAchievements() {
    return (select(
      achievementsTable,
    )..orderBy([(a) => OrderingTerm.desc(a.unlockedAt)])).watch();
  }

  Future<List<TriviaResultRow>> getAllResults() {
    return select(triviaResultsTable).get();
  }

  Future<List<AchievementRow>> getUnlockedAchievements() {
    return select(achievementsTable).get();
  }

  Future<void> insertUnlockedAchievements(
    List<AchievementsTableCompanion> entries,
  ) async {
    if (entries.isEmpty) return;
    await batch(
      (b) => b.insertAll(
        achievementsTable,
        entries,
        mode: InsertMode.insertOrIgnore,
      ),
    );
  }
}
