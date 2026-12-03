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
  String get settingsDebugTableCountsTitle => 'SQLite table counts (PA-13)';

  @override
  String get settingsDebugTableCountsSubtitle =>
      'Verify that repeated syncs do not duplicate rows';

  @override
  String get settingsDebugTableCountsRefresh => 'Refresh counts';

  @override
  String settingsDebugTableCountsError(String error) {
    return 'Failed to read tables: $error';
  }

  @override
  String get settingsDebugTamperTitle => 'Tamper test data (PA-16)';

  @override
  String get settingsDebugTamperSubtitle =>
      'Modifies Bulbasaur, Charmander\'s HP, a type, and Pikachu in SQLite to verify sync restores them';

  @override
  String settingsDebugTamperSuccess(int count) {
    return 'Test data tampered ($count rows). Sync to restore them.';
  }

  @override
  String get settingsDebugTamperEmpty =>
      'Test records not found. Sync the catalog first.';

  @override
  String settingsDebugTamperError(String error) {
    return 'Failed to tamper data: $error';
  }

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
  String connectivityRemoteDataUpdated(String time) {
    return 'Remote data · updated $time';
  }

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
  String get triviaSilhouetteSemantics => 'Silhouette of a mystery Pokémon';

  @override
  String triviaRevealedSemantics(String name) {
    return 'Image of $name';
  }

  @override
  String get triviaOptionCorrectSemantics => 'Correct answer';

  @override
  String get triviaOptionWrongSemantics => 'Your answer, incorrect';

  @override
  String triviaFeedbackCorrect(String name) {
    return 'Correct! It\'s $name';
  }

  @override
  String triviaFeedbackWrong(String name) {
    return 'Wrong. It was $name';
  }

  @override
  String triviaFeedbackTimeout(String name) {
    return 'Time\'s up. It was $name';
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

  @override
  String get catalogEyebrow => 'NATIONAL POKÉDEX';

  @override
  String get catalogTitle => 'Pokémon Catalog';

  @override
  String get catalogLoadingSemantics => 'Loading catalog';

  @override
  String get catalogSearchHint => 'Search Pokémon by name...';

  @override
  String get catalogSearchClearTooltip => 'Clear search';

  @override
  String get catalogFiltersButton => 'Filters';

  @override
  String catalogFiltersButtonCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get catalogQuickClear => 'Clear';

  @override
  String get catalogSortTooltip => 'Sort catalog';

  @override
  String get catalogSortNumberAsc => 'Number (ascending)';

  @override
  String get catalogSortNumberDesc => 'Number (descending)';

  @override
  String get catalogSortNameAsc => 'Name (A → Z)';

  @override
  String get catalogSortNameDesc => 'Name (Z → A)';

  @override
  String get catalogSortStatsDesc => 'Base stat total (high to low)';

  @override
  String get catalogSortStatsAsc => 'Base stat total (low to high)';

  @override
  String catalogSortShortNumber(String arrow) {
    return 'Number $arrow';
  }

  @override
  String catalogSortShortName(String arrow) {
    return 'Name $arrow';
  }

  @override
  String catalogSortShortStats(String arrow) {
    return 'Base total $arrow';
  }

  @override
  String catalogPartialBanner(int synced, int total) {
    return 'Partial catalog: $synced of $total downloaded';
  }

  @override
  String get catalogFilterSheetTitle => 'Filter catalog';

  @override
  String get catalogFilterClear => 'Clear';

  @override
  String get catalogFilterDone => 'Done';

  @override
  String get catalogFilterTypesTitle => 'Types';

  @override
  String get catalogFilterNoTypes => 'No types downloaded yet.';

  @override
  String get catalogFilterGenerationsTitle => 'Generation';

  @override
  String get catalogFilterNoGenerations => 'No generations downloaded yet.';

  @override
  String catalogGenerationWithRegion(int id, String region) {
    return 'Gen $id · $region';
  }

  @override
  String catalogGenerationNumber(int id) {
    return 'Generation $id';
  }

  @override
  String get catalogNoResultsLabel => 'No results';

  @override
  String get catalogNoResultsTitle => 'No Pokémon found';

  @override
  String get catalogNoResultsMessage =>
      'Try adjusting your search text or removing some active filters.';

  @override
  String get catalogClearFilters => 'Clear filters';

  @override
  String get catalogEmptyOfflineLabel => 'Offline';

  @override
  String get catalogEmptyOfflineTitle =>
      'Connect to the Internet to download the catalog';

  @override
  String get catalogEmptyOfflineMessage =>
      'No Pokémon are saved on this device yet. When you are back online, the catalog will download automatically.';

  @override
  String get catalogEmptyOnlineLabel => 'No data';

  @override
  String get catalogEmptyOnlineTitle => 'Could not load the catalog';

  @override
  String get catalogEmptyOnlineMessage =>
      'Try again to download Pokémon from PokeAPI.';

  @override
  String get catalogErrorLabel => 'Loading error';

  @override
  String get catalogErrorTitle => 'Could not load the catalog';

  @override
  String get catalogWaitingConnection => 'Waiting for connection';

  @override
  String get catalogRetryNow => 'Retry now';

  @override
  String get catalogRetry => 'Retry';

  @override
  String get catalogFailureNetwork => 'No Internet connection.';

  @override
  String get catalogFailureTimeout => 'PokeAPI took too long to respond.';

  @override
  String get catalogFailureRateLimit =>
      'PokeAPI rate-limited requests. Please wait a moment.';

  @override
  String get catalogFailureServer => 'PokeAPI is currently unavailable.';

  @override
  String get catalogFailureGeneric =>
      'An error occurred while downloading data.';

  @override
  String pokemonTileSemantics(String name, int number, String types) {
    return '$name, number $number, type $types';
  }

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyMessage =>
      'Tap the heart on a Pokémon in the catalog or detail view to save it here. Your favorites are available offline.';

  @override
  String get favoritesExploreCatalog => 'Explore catalog';

  @override
  String get favoritesLoadErrorTitle => 'Could not load favorites';

  @override
  String get favoritesLoadErrorMessage =>
      'An error occurred while reading saved data';

  @override
  String get favoritesLoadingSemantics => 'Loading favorites';

  @override
  String get favoritesCountSingle => '1 favorite';

  @override
  String favoritesCountPlural(int count) {
    return '$count favorites';
  }

  @override
  String get favoriteAddLabel => 'Add to favorites';

  @override
  String get favoriteRemoveLabel => 'Remove from favorites';

  @override
  String get detailShareCardTooltip => 'Share card';

  @override
  String get detailLoadingSemantics => 'Loading Pokémon';

  @override
  String get detailOfflineTitle => 'No offline data';

  @override
  String get detailOfflineMessage =>
      'This Pokémon is not saved on the device yet. Connect to the Internet to download it.';

  @override
  String get detailUnavailableTitle => 'Pokémon unavailable';

  @override
  String get detailUnavailableMessage =>
      'This Pokémon is not in the local catalog yet.';

  @override
  String get detailErrorTitle => 'Could not load details';

  @override
  String get detailErrorMessage =>
      'An error occurred while reading saved data.';

  @override
  String get detailSectionForms => 'Forms';

  @override
  String get detailSectionStats => 'Base stats';

  @override
  String detailStatsTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get detailSectionAbilities => 'Abilities';

  @override
  String get detailAbilityHidden => 'Hidden';

  @override
  String get detailNoAbilities => 'No abilities recorded.';

  @override
  String get detailSectionMatchups => 'Weaknesses';

  @override
  String get detailSectionEvolutions => 'Evolutions';

  @override
  String get detailNoEvolutions => 'Does not evolve.';

  @override
  String detailEvolutionCurrentSemantics(String name) {
    return '$name, current Pokémon';
  }

  @override
  String detailEvolutionOpenSemantics(String name) {
    return 'Open $name';
  }

  @override
  String get detailSectionMetadata => 'Details';

  @override
  String get detailMetadataHeight => 'Height';

  @override
  String get detailMetadataWeight => 'Weight';

  @override
  String get detailMetadataBaseExperience => 'Base experience';

  @override
  String get detailMetadataCaptureRate => 'Capture rate';

  @override
  String get detailMetadataBaseHappiness => 'Base happiness';

  @override
  String get detailMetadataEggGroups => 'Egg groups';

  @override
  String get detailSectionGames => 'Games';

  @override
  String get detailSectionMoves => 'Moves';

  @override
  String get detailPendingDownload => 'Pending download';

  @override
  String get detailNoMoves => 'This Pokémon has no recorded moves.';

  @override
  String get detailNoMovesForMethod =>
      'No moves with this method in this game.';

  @override
  String get detailMovesCountSingle => '1 move';

  @override
  String detailMovesCountPlural(int count) {
    return '$count moves';
  }

  @override
  String get detailMovesMethodLevelUp => 'Level up';

  @override
  String get detailMovesMethodMachine => 'TM / HM';

  @override
  String get detailMovesMethodEgg => 'Egg';

  @override
  String get detailMovesMethodTutor => 'Tutor';

  @override
  String get detailMovesSortLevel => 'Level';

  @override
  String get detailMovesSortName => 'Name';

  @override
  String get detailMoveClassPhysical => 'Physical';

  @override
  String get detailMoveClassSpecial => 'Special';

  @override
  String get detailMoveClassStatus => 'Status';

  @override
  String detailMovePower(String value) {
    return 'Power $value';
  }

  @override
  String detailMoveAccuracy(String value) {
    return 'Accuracy $value';
  }

  @override
  String get detailMoveInitialLevel => 'Start';

  @override
  String detailMoveLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String get detailMatchupWeak4 => '×4 Very weak';

  @override
  String get detailMatchupWeak2 => '×2 Weak';

  @override
  String get detailMatchupResistHalf => '×½ Resists';

  @override
  String get detailMatchupResistQuarter => '×¼ Strongly resists';

  @override
  String get detailMatchupImmune => '×0 Immune';

  @override
  String get detailStatHp => 'HP';

  @override
  String get detailStatAttack => 'Attack';

  @override
  String get detailStatDefense => 'Defense';

  @override
  String get detailStatSpAtk => 'Sp. Atk';

  @override
  String get detailStatSpDef => 'Sp. Def';

  @override
  String get detailStatSpeed => 'Speed';

  @override
  String detailStatSemantics(String stat, int value, String percent, int max) {
    return '$stat: $value, $percent percent of the maximum of $max';
  }

  @override
  String get detailShinyToggleTooltip => 'Toggle shiny form';

  @override
  String detailArtworkSemantics(String name) {
    return 'Artwork of $name';
  }

  @override
  String detailArtworkShinySemantics(String name) {
    return 'Shiny artwork of $name';
  }

  @override
  String get cardScreenTitle => 'Shareable card';

  @override
  String get cardPreparingSemantics => 'Preparing card';

  @override
  String get cardShareButton => 'Share';

  @override
  String get cardShareError => 'Could not generate image. Please try again.';
}
