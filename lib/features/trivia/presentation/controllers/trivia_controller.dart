import 'dart:async';
import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_answer_record.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_question.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

sealed class TriviaState {
  const TriviaState();
}

final class TriviaLoading extends TriviaState {
  const TriviaLoading();
}

final class TriviaInsufficientData extends TriviaState {
  const TriviaInsufficientData({
    required this.availableCount,
    required this.requiredCount,
    required this.isOffline,
  });

  final int availableCount;
  final int requiredCount;
  final bool isOffline;
}

final class TriviaReady extends TriviaState {
  const TriviaReady({required this.availableCount});

  final int availableCount;
}

final class TriviaPlaying extends TriviaState {
  const TriviaPlaying({
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.remainingSeconds,
    required this.score,
    required this.correctCount,
    this.selectedOptionId,
    required this.isRevealed,
  });

  final TriviaQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final int remainingSeconds;
  final int score;
  final int correctCount;
  final int? selectedOptionId;
  final bool isRevealed;

  TriviaPlaying copyWith({
    TriviaQuestion? question,
    int? questionIndex,
    int? totalQuestions,
    int? remainingSeconds,
    int? score,
    int? correctCount,
    int? selectedOptionId,
    bool clearSelectedOption = false,
    bool? isRevealed,
  }) {
    return TriviaPlaying(
      question: question ?? this.question,
      questionIndex: questionIndex ?? this.questionIndex,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      score: score ?? this.score,
      correctCount: correctCount ?? this.correctCount,
      selectedOptionId: clearSelectedOption
          ? null
          : (selectedOptionId ?? this.selectedOptionId),
      isRevealed: isRevealed ?? this.isRevealed,
    );
  }
}

final class TriviaFinished extends TriviaState {
  const TriviaFinished({
    required this.result,
    required this.isSaving,
    this.saveError,
    this.newlyUnlockedAchievements = const [],
  });

  final TriviaGameResult result;
  final bool isSaving;
  final String? saveError;
  final List<Achievement> newlyUnlockedAchievements;
}

final triviaTickIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 1),
);

final triviaRevealDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 1200),
);

class TriviaController extends Notifier<TriviaState> {
  static const _preloadLookahead = 3;

  List<TriviaCandidate> _pool = const [];
  List<TriviaQuestion> _questions = const [];
  final List<TriviaAnswerRecord> _answers = [];
  int _totalElapsedSeconds = 0;
  Timer? _questionTimer;
  Timer? _revealTimer;
  bool _disposed = false;
  int _loadGeneration = 0;

  @override
  TriviaState build() {
    _cancelTimers();
    _pool = const [];
    _questions = const [];
    _answers.clear();
    _totalElapsedSeconds = 0;
    _disposed = false;
    _loadGeneration = 0;

    ref.onDispose(() {
      _disposed = true;
      _cancelTimers();
    });

    unawaited(load(emitLoading: false));
    return const TriviaLoading();
  }

  Future<void> load({bool emitLoading = true}) async {
    final generation = ++_loadGeneration;
    _cancelTimers();
    if (emitLoading) {
      state = const TriviaLoading();
    }

    final isOnline = _isOnline();
    try {
      final candidates = await ref
          .read(triviaRepositoryProvider)
          .loadEligibleCandidates(isOnline: isOnline);
      if (_disposed || generation != _loadGeneration) return;

      _pool = candidates;
      if (candidates.length < TriviaRules.minEligiblePokemon) {
        state = TriviaInsufficientData(
          availableCount: candidates.length,
          requiredCount: TriviaRules.minEligiblePokemon,
          isOffline: !isOnline,
        );
      } else {
        state = TriviaReady(availableCount: candidates.length);
      }
    } catch (_) {
      if (_disposed || generation != _loadGeneration) return;
      state = TriviaInsufficientData(
        availableCount: 0,
        requiredCount: TriviaRules.minEligiblePokemon,
        isOffline: !isOnline,
      );
    }
  }

  Future<void> refreshPoolIfIdle() async {
    if (_disposed) return;
    if (state is! TriviaReady && state is! TriviaInsufficientData) return;

    final generation = ++_loadGeneration;
    final isOnline = _isOnline();
    try {
      final candidates = await ref
          .read(triviaRepositoryProvider)
          .loadEligibleCandidates(isOnline: isOnline);
      if (_disposed || generation != _loadGeneration) return;
      if (state is! TriviaReady && state is! TriviaInsufficientData) return;

      _pool = candidates;
      if (candidates.length < TriviaRules.minEligiblePokemon) {
        state = TriviaInsufficientData(
          availableCount: candidates.length,
          requiredCount: TriviaRules.minEligiblePokemon,
          isOffline: !isOnline,
        );
      } else {
        state = TriviaReady(availableCount: candidates.length);
      }
    } catch (_) {
      // Mantener el estado previo si falla la actualización silenciosa.
    }
  }

  void startGame() {
    if (_pool.length < TriviaRules.minEligiblePokemon) {
      unawaited(load());
      return;
    }

    _loadGeneration++;
    _cancelTimers();

    final generator = ref.read(generateTriviaQuestionProvider);
    final usedIds = <int>{};
    final generated = <TriviaQuestion>[];
    for (var i = 0; i < TriviaRules.questionsPerGame; i++) {
      final question = generator(pool: _pool, usedPokemonIds: usedIds);
      usedIds.add(question.target.pokemonId);
      generated.add(question);
    }

    _questions = generated;
    _answers.clear();
    _totalElapsedSeconds = 0;

    state = TriviaPlaying(
      question: _questions.first,
      questionIndex: 0,
      totalQuestions: _questions.length,
      remainingSeconds: TriviaRules.secondsPerQuestion,
      score: 0,
      correctCount: 0,
      isRevealed: false,
    );

    _preloadUpcoming(fromIndex: 1);
    _startQuestionTimer();
  }

  void selectOption(int pokemonId) {
    final current = state;
    if (current is! TriviaPlaying || current.isRevealed) return;
    _finishQuestion(selectedOptionId: pokemonId);
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    final tickInterval = ref.read(triviaTickIntervalProvider);
    _questionTimer = Timer.periodic(tickInterval, (_) => _onTick());
  }

  void _onTick() {
    if (_disposed) return;
    final current = state;
    if (current is! TriviaPlaying || current.isRevealed) {
      _questionTimer?.cancel();
      _questionTimer = null;
      return;
    }

    final nextSeconds = current.remainingSeconds - 1;
    if (nextSeconds <= 0) {
      state = current.copyWith(remainingSeconds: 0);
      _finishQuestion(selectedOptionId: null);
    } else {
      state = current.copyWith(remainingSeconds: nextSeconds);
    }
  }

  void _finishQuestion({required int? selectedOptionId}) {
    final current = state;
    if (current is! TriviaPlaying || current.isRevealed) return;

    _questionTimer?.cancel();
    _questionTimer = null;

    final isCorrect = selectedOptionId == current.question.target.pokemonId;
    final points = TriviaRules.calculatePoints(
      correct: isCorrect,
      remainingSeconds: current.remainingSeconds,
    );
    final elapsed = (TriviaRules.secondsPerQuestion - current.remainingSeconds)
        .clamp(0, TriviaRules.secondsPerQuestion);

    _totalElapsedSeconds += elapsed;
    _answers.add(
      TriviaAnswerRecord(
        pokemonId: current.question.target.pokemonId,
        selectedPokemonId: selectedOptionId,
        correct: isCorrect,
        pointsEarned: points,
        elapsedSeconds: elapsed,
      ),
    );

    state = current.copyWith(
      selectedOptionId: selectedOptionId,
      clearSelectedOption: selectedOptionId == null,
      isRevealed: true,
      score: current.score + points,
      correctCount: current.correctCount + (isCorrect ? 1 : 0),
    );

    final revealDelay = ref.read(triviaRevealDelayProvider);
    _revealTimer?.cancel();
    _revealTimer = Timer(revealDelay, _advanceQuestion);
  }

  void _advanceQuestion() {
    if (_disposed) return;
    final current = state;
    if (current is! TriviaPlaying) return;

    final nextIndex = current.questionIndex + 1;
    if (nextIndex >= _questions.length) {
      unawaited(
        _finishGame(score: current.score, correctCount: current.correctCount),
      );
      return;
    }

    state = TriviaPlaying(
      question: _questions[nextIndex],
      questionIndex: nextIndex,
      totalQuestions: _questions.length,
      remainingSeconds: TriviaRules.secondsPerQuestion,
      score: current.score,
      correctCount: current.correctCount,
      isRevealed: false,
    );

    _preloadUpcoming(fromIndex: nextIndex + 1);
    _startQuestionTimer();
  }

  Future<void> _finishGame({
    required int score,
    required int correctCount,
  }) async {
    _cancelTimers();
    final result = TriviaGameResult(
      score: score,
      correctAnswers: correctCount,
      totalQuestions: _questions.length,
      totalElapsedSeconds: _totalElapsedSeconds,
      playedAt: DateTime.now(),
      answers: List<TriviaAnswerRecord>.unmodifiable(_answers),
    );

    state = TriviaFinished(result: result, isSaving: true);
    try {
      final repo = ref.read(triviaRepositoryProvider);
      await repo.saveGameResult(result);
      if (_disposed) return;

      final snapshot = await repo.getStatsSnapshot();
      if (_disposed) return;

      final newlyUnlocked = ref.read(evaluateAchievementsProvider)(
        latestResult: result,
        stats: snapshot,
      );
      if (newlyUnlocked.isNotEmpty) {
        await repo.unlockAchievements(newlyUnlocked, result.playedAt);
        if (_disposed) return;
      }

      state = TriviaFinished(
        result: result,
        isSaving: false,
        newlyUnlockedAchievements: newlyUnlocked,
      );
      unawaited(_refreshPoolSilently());
    } catch (error) {
      if (_disposed) return;
      state = TriviaFinished(
        result: result,
        isSaving: false,
        saveError: '$error',
      );
    }
  }

  Future<void> _refreshPoolSilently() async {
    try {
      final candidates = await ref
          .read(triviaRepositoryProvider)
          .loadEligibleCandidates(isOnline: _isOnline());
      if (_disposed) return;
      if (candidates.isNotEmpty) {
        _pool = candidates;
      }
    } catch (_) {}
  }

  void _preloadUpcoming({required int fromIndex}) {
    if (!_isOnline() || fromIndex >= _questions.length) return;
    final repo = ref.read(triviaRepositoryProvider);
    final end = min(fromIndex + _preloadLookahead, _questions.length);
    for (var i = fromIndex; i < end; i++) {
      unawaited(repo.preloadImage(_questions[i].target.imageUrl));
    }
  }

  bool _isOnline() =>
      ref.read(serviceAvailabilityProvider) != ServiceAvailability.offline;

  void _cancelTimers() {
    _questionTimer?.cancel();
    _questionTimer = null;
    _revealTimer?.cancel();
    _revealTimer = null;
  }
}

final triviaControllerProvider =
    NotifierProvider<TriviaController, TriviaState>(TriviaController.new);

final triviaRankingProvider = StreamProvider<List<TriviaRankingEntry>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchTopRanking(),
);

final unlockedAchievementsProvider = StreamProvider<Map<Achievement, DateTime>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchUnlockedAchievements(),
);
