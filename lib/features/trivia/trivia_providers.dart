import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/database/database_providers.dart';
import 'package:pokedex/features/trivia/data/datasources/local/trivia_dao.dart';
import 'package:pokedex/features/trivia/data/repositories/trivia_repository_impl.dart';
import 'package:pokedex/features/trivia/data/services/trivia_image_cache_service.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/domain/usecases/evaluate_achievements.dart';
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_question.dart';

final triviaDaoProvider = Provider<TriviaDao>(
  (ref) => TriviaDao(ref.watch(appDatabaseProvider)),
);

final triviaImageCacheServiceProvider = Provider<TriviaImageCacheService>(
  (ref) => PokemonTriviaImageCacheService(),
);

final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => TriviaRepositoryImpl(
    triviaDao: ref.watch(triviaDaoProvider),
    imageCacheService: ref.watch(triviaImageCacheServiceProvider),
  ),
);

final generateTriviaQuestionProvider = Provider<GenerateTriviaQuestion>(
  (ref) => const GenerateTriviaQuestion(),
);

final evaluateAchievementsProvider = Provider<EvaluateAchievements>(
  (ref) => const EvaluateAchievements(),
);
