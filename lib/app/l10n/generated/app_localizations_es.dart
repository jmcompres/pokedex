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
  String get settingsDebugTableCountsTitle => 'Conteo de tablas SQLite (PA-13)';

  @override
  String get settingsDebugTableCountsSubtitle =>
      'Verifica que las sincronizaciones repetidas no dupliquen filas';

  @override
  String get settingsDebugTableCountsRefresh => 'Actualizar conteos';

  @override
  String settingsDebugTableCountsError(String error) {
    return 'Error al leer tablas: $error';
  }

  @override
  String get settingsDebugTamperTitle => 'Alterar datos de prueba (PA-16)';

  @override
  String get settingsDebugTamperSubtitle =>
      'Modifica Bulbasaur, PS de Charmander, un tipo y Pikachu en SQLite para verificar que la sincronización los restaura';

  @override
  String settingsDebugTamperSuccess(int count) {
    return 'Datos de prueba alterados ($count registros). Sincroniza para restaurarlos.';
  }

  @override
  String get settingsDebugTamperEmpty =>
      'No se encontraron los registros de prueba. Sincroniza el catálogo primero.';

  @override
  String settingsDebugTamperError(String error) {
    return 'Error al alterar datos: $error';
  }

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
  String connectivityRemoteDataUpdated(String time) {
    return 'Datos remotos · actualizado $time';
  }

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
  String get triviaSilhouetteSemantics => 'Silueta de un Pokémon misterioso';

  @override
  String triviaRevealedSemantics(String name) {
    return 'Imagen de $name';
  }

  @override
  String get triviaOptionCorrectSemantics => 'Respuesta correcta';

  @override
  String get triviaOptionWrongSemantics => 'Tu respuesta, incorrecta';

  @override
  String triviaFeedbackCorrect(String name) {
    return '¡Correcto! Es $name';
  }

  @override
  String triviaFeedbackWrong(String name) {
    return 'Incorrecto. Era $name';
  }

  @override
  String triviaFeedbackTimeout(String name) {
    return 'Se acabó el tiempo. Era $name';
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

  @override
  String get catalogEyebrow => 'POKÉDEX NACIONAL';

  @override
  String get catalogTitle => 'Catálogo Pokémon';

  @override
  String get catalogLoadingSemantics => 'Cargando catálogo';

  @override
  String get catalogSearchHint => 'Buscar Pokémon por nombre...';

  @override
  String get catalogSearchClearTooltip => 'Limpiar búsqueda';

  @override
  String get catalogFiltersButton => 'Filtros';

  @override
  String catalogFiltersButtonCount(int count) {
    return 'Filtros ($count)';
  }

  @override
  String get catalogQuickClear => 'Limpiar';

  @override
  String get catalogSortTooltip => 'Ordenar catálogo';

  @override
  String get catalogSortNumberAsc => 'Número (ascendente)';

  @override
  String get catalogSortNumberDesc => 'Número (descendente)';

  @override
  String get catalogSortNameAsc => 'Nombre (A → Z)';

  @override
  String get catalogSortNameDesc => 'Nombre (Z → A)';

  @override
  String get catalogSortStatsDesc => 'Total base (mayor a menor)';

  @override
  String get catalogSortStatsAsc => 'Total base (menor a mayor)';

  @override
  String catalogSortShortNumber(String arrow) {
    return 'Número $arrow';
  }

  @override
  String catalogSortShortName(String arrow) {
    return 'Nombre $arrow';
  }

  @override
  String catalogSortShortStats(String arrow) {
    return 'Total base $arrow';
  }

  @override
  String catalogPartialBanner(int synced, int total) {
    return 'Catálogo parcial: $synced de $total descargados';
  }

  @override
  String get catalogFilterSheetTitle => 'Filtrar catálogo';

  @override
  String get catalogFilterClear => 'Limpiar';

  @override
  String get catalogFilterDone => 'Listo';

  @override
  String get catalogFilterTypesTitle => 'Tipos';

  @override
  String get catalogFilterNoTypes => 'Aún no hay tipos descargados.';

  @override
  String get catalogFilterGenerationsTitle => 'Generación';

  @override
  String get catalogFilterNoGenerations =>
      'Aún no hay generaciones descargadas.';

  @override
  String catalogGenerationWithRegion(int id, String region) {
    return 'Gen $id · $region';
  }

  @override
  String catalogGenerationNumber(int id) {
    return 'Generación $id';
  }

  @override
  String get catalogNoResultsLabel => 'Sin resultados';

  @override
  String get catalogNoResultsTitle => 'No se encontraron Pokémon';

  @override
  String get catalogNoResultsMessage =>
      'Prueba ajustando el texto de búsqueda o quitando alguno de los filtros activos.';

  @override
  String get catalogClearFilters => 'Limpiar filtros';

  @override
  String get catalogEmptyOfflineLabel => 'Sin conexión';

  @override
  String get catalogEmptyOfflineTitle =>
      'Conéctate a Internet para descargar el catálogo';

  @override
  String get catalogEmptyOfflineMessage =>
      'Todavía no hay Pokémon guardados en este dispositivo. Cuando vuelvas a tener conexión, el catálogo se descargará automáticamente.';

  @override
  String get catalogEmptyOnlineLabel => 'Sin datos';

  @override
  String get catalogEmptyOnlineTitle => 'No se pudo cargar el catálogo';

  @override
  String get catalogEmptyOnlineMessage =>
      'Intenta de nuevo para descargar los Pokémon desde PokeAPI.';

  @override
  String get catalogErrorLabel => 'Error de carga';

  @override
  String get catalogErrorTitle => 'No se pudo cargar el catálogo';

  @override
  String get catalogWaitingConnection => 'Esperando conexión';

  @override
  String get catalogRetryNow => 'Reintentar ahora';

  @override
  String get catalogRetry => 'Reintentar';

  @override
  String get catalogFailureNetwork => 'No hay conexión a Internet.';

  @override
  String get catalogFailureTimeout => 'PokeAPI tardó demasiado en responder.';

  @override
  String get catalogFailureRateLimit =>
      'PokeAPI limitó las peticiones. Espera un momento.';

  @override
  String get catalogFailureServer =>
      'PokeAPI no está disponible en este momento.';

  @override
  String get catalogFailureGeneric =>
      'Ocurrió un error al descargar los datos.';

  @override
  String pokemonTileSemantics(String name, int number, String types) {
    return '$name, número $number, tipo $types';
  }

  @override
  String get favoritesEmptyTitle => 'Aún no tienes favoritos';

  @override
  String get favoritesEmptyMessage =>
      'Toca el corazón de un Pokémon en el catálogo o en su detalle para guardarlo aquí. Tus favoritos se pueden ver sin conexión.';

  @override
  String get favoritesExploreCatalog => 'Explorar el catálogo';

  @override
  String get favoritesLoadErrorTitle => 'No se pudieron cargar los favoritos';

  @override
  String get favoritesLoadErrorMessage =>
      'Ocurrió un error al leer los datos guardados';

  @override
  String get favoritesLoadingSemantics => 'Cargando favoritos';

  @override
  String get favoritesCountSingle => '1 favorito';

  @override
  String favoritesCountPlural(int count) {
    return '$count favoritos';
  }

  @override
  String get favoriteAddLabel => 'Agregar a favoritos';

  @override
  String get favoriteRemoveLabel => 'Quitar de favoritos';

  @override
  String get detailShareCardTooltip => 'Compartir tarjeta';

  @override
  String get detailLoadingSemantics => 'Cargando Pokémon';

  @override
  String get detailOfflineTitle => 'Sin datos offline';

  @override
  String get detailOfflineMessage =>
      'Este Pokémon todavía no está guardado en el dispositivo. Conéctate a internet para descargarlo.';

  @override
  String get detailUnavailableTitle => 'Pokémon no disponible';

  @override
  String get detailUnavailableMessage =>
      'Este Pokémon todavía no está en el catálogo local.';

  @override
  String get detailErrorTitle => 'No se pudo cargar el detalle';

  @override
  String get detailErrorMessage =>
      'Ocurrió un error al leer los datos guardados.';

  @override
  String get detailSectionForms => 'Formas';

  @override
  String get detailSectionStats => 'Estadísticas base';

  @override
  String detailStatsTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get detailSectionAbilities => 'Habilidades';

  @override
  String get detailAbilityHidden => 'Oculta';

  @override
  String get detailNoAbilities => 'Sin habilidades registradas.';

  @override
  String get detailSectionMatchups => 'Debilidades';

  @override
  String get detailSectionEvolutions => 'Evoluciones';

  @override
  String get detailNoEvolutions => 'No evoluciona.';

  @override
  String detailEvolutionCurrentSemantics(String name) {
    return '$name, el Pokémon actual';
  }

  @override
  String detailEvolutionOpenSemantics(String name) {
    return 'Abrir $name';
  }

  @override
  String get detailSectionMetadata => 'Datos';

  @override
  String get detailMetadataHeight => 'Altura';

  @override
  String get detailMetadataWeight => 'Peso';

  @override
  String get detailMetadataBaseExperience => 'Experiencia base';

  @override
  String get detailMetadataCaptureRate => 'Ratio de captura';

  @override
  String get detailMetadataBaseHappiness => 'Felicidad base';

  @override
  String get detailMetadataEggGroups => 'Grupos huevo';

  @override
  String get detailSectionGames => 'Juegos';

  @override
  String get detailSectionMoves => 'Movimientos';

  @override
  String get detailPendingDownload => 'Pendiente de descarga';

  @override
  String get detailNoMoves => 'Este Pokémon no tiene movimientos registrados.';

  @override
  String get detailNoMovesForMethod =>
      'Sin movimientos con este método en este juego.';

  @override
  String get detailMovesCountSingle => '1 movimiento';

  @override
  String detailMovesCountPlural(int count) {
    return '$count movimientos';
  }

  @override
  String get detailMovesMethodLevelUp => 'Por nivel';

  @override
  String get detailMovesMethodMachine => 'MT / MO';

  @override
  String get detailMovesMethodEgg => 'Huevo';

  @override
  String get detailMovesMethodTutor => 'Tutor';

  @override
  String get detailMovesSortLevel => 'Nivel';

  @override
  String get detailMovesSortName => 'Nombre';

  @override
  String get detailMoveClassPhysical => 'Físico';

  @override
  String get detailMoveClassSpecial => 'Especial';

  @override
  String get detailMoveClassStatus => 'Estado';

  @override
  String detailMovePower(String value) {
    return 'Poder $value';
  }

  @override
  String detailMoveAccuracy(String value) {
    return 'Precisión $value';
  }

  @override
  String get detailMoveInitialLevel => 'Inicial';

  @override
  String detailMoveLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String get detailMatchupWeak4 => '×4 Muy débil';

  @override
  String get detailMatchupWeak2 => '×2 Débil';

  @override
  String get detailMatchupResistHalf => '×½ Resiste';

  @override
  String get detailMatchupResistQuarter => '×¼ Resiste mucho';

  @override
  String get detailMatchupImmune => '×0 Inmune';

  @override
  String get detailStatHp => 'PS';

  @override
  String get detailStatAttack => 'Ataque';

  @override
  String get detailStatDefense => 'Defensa';

  @override
  String get detailStatSpAtk => 'At. Esp.';

  @override
  String get detailStatSpDef => 'Def. Esp.';

  @override
  String get detailStatSpeed => 'Velocidad';

  @override
  String detailStatSemantics(String stat, int value, String percent, int max) {
    return '$stat: $value, $percent por ciento del máximo de $max';
  }

  @override
  String get detailShinyToggleTooltip => 'Ver forma variocolor';

  @override
  String detailArtworkSemantics(String name) {
    return 'Ilustración de $name';
  }

  @override
  String detailArtworkShinySemantics(String name) {
    return 'Ilustración variocolor de $name';
  }

  @override
  String get cardScreenTitle => 'Tarjeta para compartir';

  @override
  String get cardPreparingSemantics => 'Preparando la tarjeta';

  @override
  String get cardShareButton => 'Compartir';

  @override
  String get cardShareError =>
      'No se pudo generar la imagen. Inténtalo de nuevo.';
}
