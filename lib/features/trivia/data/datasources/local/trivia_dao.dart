import 'package:drift/drift.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/catalog/pokemon_table.dart';
import 'package:pokedex/core/database/tables/user/trivia_answers_table.dart';
import 'package:pokedex/core/database/tables/user/trivia_results_table.dart';

part 'trivia_dao.g.dart';

@DriftAccessor(tables: [PokemonTable, TriviaResultsTable, TriviaAnswersTable])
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
}
