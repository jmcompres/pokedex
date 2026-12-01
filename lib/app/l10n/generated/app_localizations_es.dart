// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Pokédex Offline-First';

  @override
  String get navCatalog => 'Catálogo';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get settingsThemeSection => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String get settingsLanguageEnglish => 'Inglés';

  @override
  String get settingsDebugSection => 'Herramientas de depuración';

  @override
  String get settingsSimulateOutageTitle => 'Simular API caída';

  @override
  String get settingsSimulateOutageSubtitle =>
      'Mantiene la red activa, pero bloquea consultas GraphQL y health checks';

  @override
  String get connectivityOnline => 'Online';

  @override
  String get connectivityOffline => 'Offline';

  @override
  String get connectivityServiceUnavailable => 'Servicio no disponible';

  @override
  String get connectivitySyncing => 'Sincronizando...';

  @override
  String connectivityLocalDataLastSync(String time) {
    return 'Datos locales · última sincronización $time';
  }

  @override
  String get connectivityLocalDataNoSync =>
      'Datos locales · sin sincronización previa';

  @override
  String get connectivityNoLocalData => 'Sin datos locales';

  @override
  String get connectivityApiNoResponse =>
      'Internet disponible · API sin respuesta';

  @override
  String connectivityApiNoResponseRetry(int seconds) {
    return 'Internet disponible · API sin respuesta · reintento $seconds s';
  }

  @override
  String connectivityApiNoResponseLastSync(String time) {
    return 'Internet disponible · API sin respuesta · última sincronización $time';
  }

  @override
  String get connectivityVerifying => 'Verificando disponibilidad del servicio';

  @override
  String connectivityUpdatingCatalog(int synced, int total) {
    return 'Actualizando catálogo ($synced de $total) · puedes seguir navegando';
  }

  @override
  String get connectivityUpdatingLocalData =>
      'Actualizando datos locales · puedes seguir navegando';

  @override
  String connectivitySemanticsStatus(String title, String subtitle) {
    return 'Estado de conexión: $title. $subtitle';
  }

  @override
  String get triviaPreparing => 'Preparando trivia...';

  @override
  String get triviaTabPlay => 'Jugar';

  @override
  String get triviaTabRanking => 'Ranking';

  @override
  String get triviaTabAchievements => 'Logros';

  @override
  String get triviaReadyTitle => '¿Quién es este Pokémon?';

  @override
  String triviaReadyAvailableCount(int count) {
    return '$count Pokémon disponibles en caché para jugar sin conexión.';
  }

  @override
  String triviaRuleQuestions(int questions) {
    return '$questions preguntas sin repetir Pokémon';
  }

  @override
  String triviaRuleSeconds(int seconds) {
    return '$seconds segundos por pregunta';
  }

  @override
  String triviaRuleScoring(int basePoints, int bonusPoints) {
    return '$basePoints pts por acierto + $bonusPoints pts por segundo restante';
  }

  @override
  String get triviaStartGame => 'Comenzar partida';

  @override
  String triviaQuestionCounter(int current, int total) {
    return 'Pregunta $current / $total';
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
  String get triviaInsufficientTitle => 'Datos insuficientes para la trivia';

  @override
  String triviaInsufficientOfflineMessage(int available, int required) {
    return 'Estás sin conexión y solo hay $available de $required Pokémon con imagen guardada en caché. Conéctate a Internet y explora el catálogo para guardar más imágenes antes de jugar offline.';
  }

  @override
  String triviaInsufficientOnlineMessage(int available, int required) {
    return 'Se necesitan al menos $required Pokémon con imagen disponible en caché para iniciar la trivia (actualmente hay $available). Abre el catálogo para sincronizar más Pokémon o vuelve a intentarlo.';
  }

  @override
  String triviaInsufficientProgress(int available, int required) {
    return '$available / $required Pokémon disponibles en caché';
  }

  @override
  String get triviaGoToCatalog => 'Ir al catálogo';

  @override
  String get triviaRetry => 'Reintentar';

  @override
  String get triviaResultTitle => '¡Partida finalizada!';

  @override
  String triviaResultAccuracy(int percent) {
    return 'Precisión del $percent %';
  }

  @override
  String get triviaResultScoreLabel => 'Puntuación';

  @override
  String get triviaResultCorrectLabel => 'Aciertos';

  @override
  String get triviaResultTimeLabel => 'Tiempo';

  @override
  String get triviaResultSaving => 'Guardando resultado...';

  @override
  String get triviaResultSaveError =>
      'No se pudo guardar el resultado en la base local.';

  @override
  String get triviaResultSaved => 'Resultado guardado localmente';

  @override
  String get triviaPlayAgain => 'Jugar de nuevo';

  @override
  String get triviaViewRanking => 'Ver ranking';

  @override
  String get triviaViewAchievements => 'Ver logros';

  @override
  String triviaElapsedSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String triviaElapsedMinutesSeconds(int minutes, String seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get triviaAchievementUnlockedSingle => '¡Logro desbloqueado!';

  @override
  String triviaAchievementUnlockedMultiple(int count) {
    return '¡$count logros desbloqueados!';
  }

  @override
  String get triviaRankingError => 'No se pudo cargar el ranking local.';

  @override
  String get triviaRankingEmptyTitle => 'Todavía no hay partidas registradas';

  @override
  String get triviaRankingEmptyMessage =>
      'Completa una partida de trivia para aparecer en el ranking local Top 10.';

  @override
  String get triviaRankingHeader => 'Top 10 mejores partidas (local)';

  @override
  String triviaRankingCorrectCount(int correct, int total) {
    return '$correct/$total aciertos';
  }

  @override
  String get triviaAchievementsError =>
      'No se pudieron cargar los logros locales.';

  @override
  String triviaAchievementsSummary(int unlocked, int total) {
    return '$unlocked de $total logros desbloqueados';
  }

  @override
  String get triviaAchievementUnlockedBadge => 'Desbloqueado';

  @override
  String get triviaAchievementLockedBadge => 'Bloqueado';

  @override
  String triviaAchievementRequirementLabel(String requirement) {
    return 'Requisito: $requirement';
  }

  @override
  String triviaAchievementUnlockedOn(String date) {
    return 'Obtenido el $date';
  }

  @override
  String get achievementFirstGameTitle => 'Primera partida';

  @override
  String get achievementFirstGameDescription =>
      'Completaste tu primera partida de trivia.';

  @override
  String get achievementFirstGameRequirement => 'Completa 1 partida de trivia';

  @override
  String get achievementPerfectScoreTitle => 'Maestro Pokédex';

  @override
  String get achievementPerfectScoreDescription =>
      'Acertaste todas las preguntas de una partida.';

  @override
  String get achievementPerfectScoreRequirement =>
      'Consigue 10/10 aciertos en una partida';

  @override
  String get achievementFiveGamesTitle => 'Entrenador constante';

  @override
  String get achievementFiveGamesDescription =>
      'Has completado 5 partidas de trivia.';

  @override
  String get achievementFiveGamesRequirement => 'Juega 5 partidas completas';

  @override
  String get achievementStreakFiveTitle => 'Racha imparable';

  @override
  String get achievementStreakFiveDescription =>
      'Encadenaste 5 aciertos consecutivos.';

  @override
  String get achievementStreakFiveRequirement =>
      'Acierta 5 preguntas seguidas en una partida';

  @override
  String get achievementScore1000Title => 'Mil puntos';

  @override
  String get achievementScore1000Description =>
      'Superaste los 1 000 puntos acumulados.';

  @override
  String get achievementScore1000Requirement => 'Acumula 1 000 puntos en total';

  @override
  String get achievementScore5000Title => 'Leyenda de la trivia';

  @override
  String get achievementScore5000Description =>
      'Superaste los 5 000 puntos acumulados.';

  @override
  String get achievementScore5000Requirement => 'Acumula 5 000 puntos en total';
}
