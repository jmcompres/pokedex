// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Offline-First Pokédex';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsThemeSection => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageSpanish => 'Spanish';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsDebugSection => 'Debug tools';

  @override
  String get settingsSimulateOutageTitle => 'Simulate API outage';

  @override
  String get settingsSimulateOutageSubtitle =>
      'Keeps network active, but blocks GraphQL queries and health checks';

  @override
  String get connectivityOnline => 'Online';

  @override
  String get connectivityOffline => 'Offline';

  @override
  String get connectivityServiceUnavailable => 'Service unavailable';

  @override
  String get connectivitySyncing => 'Syncing...';

  @override
  String connectivityLocalDataLastSync(String time) {
    return 'Local data · last sync $time';
  }

  @override
  String get connectivityLocalDataNoSync => 'Local data · no previous sync';

  @override
  String get connectivityNoLocalData => 'No local data';

  @override
  String get connectivityApiNoResponse =>
      'Internet available · API unresponsive';

  @override
  String connectivityApiNoResponseRetry(int seconds) {
    return 'Internet available · API unresponsive · retry in $seconds s';
  }

  @override
  String connectivityApiNoResponseLastSync(String time) {
    return 'Internet available · API unresponsive · last sync $time';
  }

  @override
  String get connectivityVerifying => 'Checking service availability';

  @override
  String connectivityUpdatingCatalog(int synced, int total) {
    return 'Updating catalog ($synced of $total) · you can keep browsing';
  }

  @override
  String get connectivityUpdatingLocalData =>
      'Updating local data · you can keep browsing';

  @override
  String connectivitySemanticsStatus(String title, String subtitle) {
    return 'Connection status: $title. $subtitle';
  }

  @override
  String get triviaPreparing => 'Preparing trivia...';

  @override
  String get triviaTabPlay => 'Play';

  @override
  String get triviaTabRanking => 'Leaderboard';

  @override
  String get triviaTabAchievements => 'Achievements';

  @override
  String get triviaReadyTitle => 'Who\'s that Pokémon?';

  @override
  String triviaReadyAvailableCount(int count) {
    return '$count cached Pokémon available to play offline.';
  }

  @override
  String triviaRuleQuestions(int questions) {
    return '$questions questions without repeating Pokémon';
  }

  @override
  String triviaRuleSeconds(int seconds) {
    return '$seconds seconds per question';
  }

  @override
  String triviaRuleScoring(int basePoints, int bonusPoints) {
    return '$basePoints pts per correct answer + $bonusPoints pts per remaining second';
  }

  @override
  String get triviaStartGame => 'Start game';

  @override
  String triviaQuestionCounter(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String triviaPointsValue(String score) {
    return '$score pts';
  }

  @override
  String triviaSecondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get triviaInsufficientTitle => 'Not enough data for trivia';

  @override
  String triviaInsufficientOfflineMessage(int available, int required) {
    return 'You are offline and only $available of $required Pokémon have cached images. Connect to the Internet and browse the catalog to cache more images before playing offline.';
  }

  @override
  String triviaInsufficientOnlineMessage(int available, int required) {
    return 'At least $required Pokémon with cached images are required to start trivia (currently $available). Open the catalog to sync more Pokémon or try again.';
  }

  @override
  String triviaInsufficientProgress(int available, int required) {
    return '$available / $required Pokémon available in cache';
  }

  @override
  String get triviaGoToCatalog => 'Go to catalog';

  @override
  String get triviaRetry => 'Retry';

  @override
  String get triviaResultTitle => 'Game finished!';

  @override
  String triviaResultAccuracy(int percent) {
    return '$percent% accuracy';
  }

  @override
  String get triviaResultScoreLabel => 'Score';

  @override
  String get triviaResultCorrectLabel => 'Correct';

  @override
  String get triviaResultTimeLabel => 'Time';

  @override
  String get triviaResultSaving => 'Saving result...';

  @override
  String get triviaResultSaveError =>
      'Could not save the result to the local database.';

  @override
  String get triviaResultSaved => 'Result saved locally';

  @override
  String get triviaPlayAgain => 'Play again';

  @override
  String get triviaViewRanking => 'View leaderboard';

  @override
  String get triviaViewAchievements => 'View achievements';

  @override
  String triviaElapsedSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String triviaElapsedMinutesSeconds(int minutes, String seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get triviaAchievementUnlockedSingle => 'Achievement unlocked!';

  @override
  String triviaAchievementUnlockedMultiple(int count) {
    return '$count achievements unlocked!';
  }

  @override
  String get triviaRankingError => 'Could not load the local leaderboard.';

  @override
  String get triviaRankingEmptyTitle => 'No games recorded yet';

  @override
  String get triviaRankingEmptyMessage =>
      'Complete a trivia game to appear in the local Top 10 leaderboard.';

  @override
  String get triviaRankingHeader => 'Top 10 best games (local)';

  @override
  String triviaRankingCorrectCount(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String get triviaAchievementsError => 'Could not load local achievements.';

  @override
  String triviaAchievementsSummary(int unlocked, int total) {
    return '$unlocked of $total achievements unlocked';
  }

  @override
  String get triviaAchievementUnlockedBadge => 'Unlocked';

  @override
  String get triviaAchievementLockedBadge => 'Locked';

  @override
  String triviaAchievementRequirementLabel(String requirement) {
    return 'Requirement: $requirement';
  }

  @override
  String triviaAchievementUnlockedOn(String date) {
    return 'Unlocked on $date';
  }

  @override
  String get achievementFirstGameTitle => 'First game';

  @override
  String get achievementFirstGameDescription =>
      'You completed your first trivia game.';

  @override
  String get achievementFirstGameRequirement => 'Complete 1 trivia game';

  @override
  String get achievementPerfectScoreTitle => 'Pokédex Master';

  @override
  String get achievementPerfectScoreDescription =>
      'You answered every question in a game correctly.';

  @override
  String get achievementPerfectScoreRequirement =>
      'Get 10/10 correct answers in a game';

  @override
  String get achievementFiveGamesTitle => 'Dedicated Trainer';

  @override
  String get achievementFiveGamesDescription =>
      'You have completed 5 trivia games.';

  @override
  String get achievementFiveGamesRequirement => 'Play 5 complete games';

  @override
  String get achievementStreakFiveTitle => 'Unstoppable Streak';

  @override
  String get achievementStreakFiveDescription =>
      'You chained 5 consecutive correct answers.';

  @override
  String get achievementStreakFiveRequirement =>
      'Answer 5 questions in a row correctly';

  @override
  String get achievementScore1000Title => 'One Thousand Points';

  @override
  String get achievementScore1000Description =>
      'You reached 1,000 cumulative points.';

  @override
  String get achievementScore1000Requirement => 'Accumulate 1,000 total points';

  @override
  String get achievementScore5000Title => 'Trivia Legend';

  @override
  String get achievementScore5000Description =>
      'You reached 5,000 cumulative points.';

  @override
  String get achievementScore5000Requirement => 'Accumulate 5,000 total points';
}
