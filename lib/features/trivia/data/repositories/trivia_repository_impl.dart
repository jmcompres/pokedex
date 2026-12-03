import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/trivia/data/datasources/local/trivia_dao.dart';
import 'package:pokedex/features/trivia/data/services/trivia_image_cache_service.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats_snapshot.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';

class TriviaRepositoryImpl implements TriviaRepository {
  const TriviaRepositoryImpl({
    required this.triviaDao,
    required this.imageCacheService,
  });

  final TriviaDao triviaDao;
  final TriviaImageCacheService imageCacheService;

  static const _warmupBuffer = 5;
  static const _preloadBatchSize = 5;

  @override
  Future<List<TriviaCandidate>> loadEligibleCandidates({
    required bool isOnline,
  }) async {
    final rows = await triviaDao.getDefaultPokemonForTrivia();
    final eligible = <TriviaCandidate>[];
    final pending = <PokemonRow>[];

    for (final row in rows) {
      final cachedUrl = await _resolveCachedImageUrl(row);
      if (cachedUrl != null) {
        eligible.add(
          TriviaCandidate(
            pokemonId: row.id,
            name: row.name,
            imageUrl: cachedUrl,
          ),
        );
      } else {
        pending.add(row);
      }
    }

    if (isOnline &&
        eligible.length < TriviaRules.minEligiblePokemon &&
        pending.isNotEmpty) {
      pending.shuffle();
      const targetCount = TriviaRules.minEligiblePokemon + _warmupBuffer;
      final toWarmup = pending.take(targetCount - eligible.length).toList();

      for (var i = 0; i < toWarmup.length; i += _preloadBatchSize) {
        final batch = toWarmup.skip(i).take(_preloadBatchSize);
        await Future.wait(
          batch.map((row) async {
            final preferredUrl = row.artworkUrl ?? row.spriteUrl;
            if (preferredUrl == null) return;
            await imageCacheService.preload(preferredUrl);
            final cachedUrl = await _resolveCachedImageUrl(row);
            if (cachedUrl != null) {
              eligible.add(
                TriviaCandidate(
                  pokemonId: row.id,
                  name: row.name,
                  imageUrl: cachedUrl,
                ),
              );
            }
          }),
        );
      }
    }

    return eligible;
  }

  Future<String?> _resolveCachedImageUrl(PokemonRow row) async {
    final artworkUrl = row.artworkUrl;
    if (artworkUrl != null && await imageCacheService.isCached(artworkUrl)) {
      return artworkUrl;
    }

    final spriteUrl = row.spriteUrl;
    if (spriteUrl != null && await imageCacheService.isCached(spriteUrl)) {
      return spriteUrl;
    }

    return null;
  }

  @override
  Future<void> preloadImage(String url) => imageCacheService.preload(url);

  @override
  Future<int> saveGameResult(TriviaGameResult result) {
    return triviaDao.saveResultWithAnswers(
      result: TriviaResultsTableCompanion.insert(
        score: result.score,
        correctAnswers: result.correctAnswers,
        totalQuestions: result.totalQuestions,
        playedAt: result.playedAt,
      ),
      buildAnswers: (resultId) => [
        for (final answer in result.answers)
          TriviaAnswersTableCompanion.insert(
            triviaResultId: resultId,
            pokemonId: answer.pokemonId,
            correct: answer.correct,
          ),
      ],
    );
  }

  @override
  Stream<List<TriviaRankingEntry>> watchTopRanking({int limit = 10}) {
    return triviaDao
        .watchTopResults(limit: limit)
        .map(
          (rows) => [
            for (final row in rows)
              TriviaRankingEntry(
                id: row.id,
                score: row.score,
                correctAnswers: row.correctAnswers,
                totalQuestions: row.totalQuestions,
                playedAt: row.playedAt,
              ),
          ],
        );
  }

  @override
  Stream<Map<Achievement, DateTime>> watchUnlockedAchievements() {
    return triviaDao.watchUnlockedAchievements().map((rows) {
      final map = <Achievement, DateTime>{};
      for (final row in rows) {
        final achievement = Achievement.fromKey(row.achievementKey);
        if (achievement != null) {
          map[achievement] = row.unlockedAt;
        }
      }
      return Map<Achievement, DateTime>.unmodifiable(map);
    });
  }

  @override
  Future<TriviaStatsSnapshot> getStatsSnapshot() async {
    final results = await triviaDao.getAllResults();
    final unlockedRows = await triviaDao.getUnlockedAchievements();

    final cumulativeScore = results.fold<int>(0, (sum, row) => sum + row.score);
    final alreadyUnlocked = <Achievement>{
      for (final row in unlockedRows) ?Achievement.fromKey(row.achievementKey),
    };

    return TriviaStatsSnapshot(
      totalGamesPlayed: results.length,
      cumulativeScore: cumulativeScore,
      alreadyUnlocked: Set<Achievement>.unmodifiable(alreadyUnlocked),
    );
  }

  @override
  Future<void> unlockAchievements(
    List<Achievement> achievements,
    DateTime unlockedAt,
  ) {
    if (achievements.isEmpty) return Future<void>.value();
    return triviaDao.insertUnlockedAchievements([
      for (final achievement in achievements)
        AchievementsTableCompanion.insert(
          achievementKey: achievement.key,
          unlockedAt: unlockedAt,
        ),
    ]);
  }
}
