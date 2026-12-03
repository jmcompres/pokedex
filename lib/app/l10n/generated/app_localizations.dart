import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokédex Offline-First'**
  String get appTitle;

  /// No description provided for @navCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get navCatalog;

  /// No description provided for @navFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get navFavorites;

  /// No description provided for @navTrivia.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get navTrivia;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @settingsThemeSection.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsThemeSection;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get settingsLanguageSpanish;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsDebugSection.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de depuración'**
  String get settingsDebugSection;

  /// No description provided for @settingsSimulateOutageTitle.
  ///
  /// In es, this message translates to:
  /// **'Simular API caída'**
  String get settingsSimulateOutageTitle;

  /// No description provided for @settingsSimulateOutageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mantiene la red activa, pero bloquea consultas GraphQL y health checks'**
  String get settingsSimulateOutageSubtitle;

  /// No description provided for @settingsDebugTableCountsTitle.
  ///
  /// In es, this message translates to:
  /// **'Conteo de tablas SQLite (PA-13)'**
  String get settingsDebugTableCountsTitle;

  /// No description provided for @settingsDebugTableCountsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Verifica que las sincronizaciones repetidas no dupliquen filas'**
  String get settingsDebugTableCountsSubtitle;

  /// No description provided for @settingsDebugTableCountsRefresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar conteos'**
  String get settingsDebugTableCountsRefresh;

  /// No description provided for @settingsDebugTableCountsError.
  ///
  /// In es, this message translates to:
  /// **'Error al leer tablas: {error}'**
  String settingsDebugTableCountsError(String error);

  /// No description provided for @settingsDebugTamperTitle.
  ///
  /// In es, this message translates to:
  /// **'Alterar datos de prueba (PA-16)'**
  String get settingsDebugTamperTitle;

  /// No description provided for @settingsDebugTamperSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Modifica Bulbasaur, PS de Charmander, un tipo y Pikachu en SQLite para verificar que la sincronización los restaura'**
  String get settingsDebugTamperSubtitle;

  /// No description provided for @settingsDebugTamperSuccess.
  ///
  /// In es, this message translates to:
  /// **'Datos de prueba alterados ({count} registros). Sincroniza para restaurarlos.'**
  String settingsDebugTamperSuccess(int count);

  /// No description provided for @settingsDebugTamperEmpty.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron los registros de prueba. Sincroniza el catálogo primero.'**
  String get settingsDebugTamperEmpty;

  /// No description provided for @settingsDebugTamperError.
  ///
  /// In es, this message translates to:
  /// **'Error al alterar datos: {error}'**
  String settingsDebugTamperError(String error);

  /// No description provided for @connectivityOnline.
  ///
  /// In es, this message translates to:
  /// **'Online'**
  String get connectivityOnline;

  /// No description provided for @connectivityOffline.
  ///
  /// In es, this message translates to:
  /// **'Offline'**
  String get connectivityOffline;

  /// No description provided for @connectivityServiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get connectivityServiceUnavailable;

  /// No description provided for @connectivitySyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando...'**
  String get connectivitySyncing;

  /// No description provided for @connectivityLocalDataLastSync.
  ///
  /// In es, this message translates to:
  /// **'Datos locales · última sincronización {time}'**
  String connectivityLocalDataLastSync(String time);

  /// No description provided for @connectivityLocalDataNoSync.
  ///
  /// In es, this message translates to:
  /// **'Datos locales · sin sincronización previa'**
  String get connectivityLocalDataNoSync;

  /// No description provided for @connectivityRemoteDataUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos remotos · actualizado {time}'**
  String connectivityRemoteDataUpdated(String time);

  /// No description provided for @connectivityNoLocalData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos locales'**
  String get connectivityNoLocalData;

  /// No description provided for @connectivityApiNoResponse.
  ///
  /// In es, this message translates to:
  /// **'Internet disponible · API sin respuesta'**
  String get connectivityApiNoResponse;

  /// No description provided for @connectivityApiNoResponseRetry.
  ///
  /// In es, this message translates to:
  /// **'Internet disponible · API sin respuesta · reintento {seconds} s'**
  String connectivityApiNoResponseRetry(int seconds);

  /// No description provided for @connectivityApiNoResponseLastSync.
  ///
  /// In es, this message translates to:
  /// **'Internet disponible · API sin respuesta · última sincronización {time}'**
  String connectivityApiNoResponseLastSync(String time);

  /// No description provided for @connectivityVerifying.
  ///
  /// In es, this message translates to:
  /// **'Verificando disponibilidad del servicio'**
  String get connectivityVerifying;

  /// No description provided for @connectivityUpdatingCatalog.
  ///
  /// In es, this message translates to:
  /// **'Actualizando catálogo ({synced} de {total}) · puedes seguir navegando'**
  String connectivityUpdatingCatalog(int synced, int total);

  /// No description provided for @connectivityUpdatingLocalData.
  ///
  /// In es, this message translates to:
  /// **'Actualizando datos locales · puedes seguir navegando'**
  String get connectivityUpdatingLocalData;

  /// No description provided for @connectivitySemanticsStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado de conexión: {title}. {subtitle}'**
  String connectivitySemanticsStatus(String title, String subtitle);

  /// No description provided for @triviaPreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparando trivia...'**
  String get triviaPreparing;

  /// No description provided for @triviaTabPlay.
  ///
  /// In es, this message translates to:
  /// **'Jugar'**
  String get triviaTabPlay;

  /// No description provided for @triviaTabRanking.
  ///
  /// In es, this message translates to:
  /// **'Ranking'**
  String get triviaTabRanking;

  /// No description provided for @triviaTabAchievements.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get triviaTabAchievements;

  /// No description provided for @triviaReadyTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quién es este Pokémon?'**
  String get triviaReadyTitle;

  /// No description provided for @triviaReadyAvailableCount.
  ///
  /// In es, this message translates to:
  /// **'{count} Pokémon disponibles en caché para jugar sin conexión.'**
  String triviaReadyAvailableCount(int count);

  /// No description provided for @triviaRuleQuestions.
  ///
  /// In es, this message translates to:
  /// **'{questions} preguntas sin repetir Pokémon'**
  String triviaRuleQuestions(int questions);

  /// No description provided for @triviaRuleSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds} segundos por pregunta'**
  String triviaRuleSeconds(int seconds);

  /// No description provided for @triviaRuleScoring.
  ///
  /// In es, this message translates to:
  /// **'{basePoints} pts por acierto + {bonusPoints} pts por segundo restante'**
  String triviaRuleScoring(int basePoints, int bonusPoints);

  /// No description provided for @triviaStartGame.
  ///
  /// In es, this message translates to:
  /// **'Comenzar partida'**
  String get triviaStartGame;

  /// No description provided for @triviaQuestionCounter.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {current} / {total}'**
  String triviaQuestionCounter(int current, int total);

  /// No description provided for @triviaPointsValue.
  ///
  /// In es, this message translates to:
  /// **'{score} pts'**
  String triviaPointsValue(String score);

  /// No description provided for @triviaSecondsShort.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s'**
  String triviaSecondsShort(int seconds);

  /// No description provided for @triviaSilhouetteSemantics.
  ///
  /// In es, this message translates to:
  /// **'Silueta de un Pokémon misterioso'**
  String get triviaSilhouetteSemantics;

  /// No description provided for @triviaRevealedSemantics.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {name}'**
  String triviaRevealedSemantics(String name);

  /// No description provided for @triviaOptionCorrectSemantics.
  ///
  /// In es, this message translates to:
  /// **'Respuesta correcta'**
  String get triviaOptionCorrectSemantics;

  /// No description provided for @triviaOptionWrongSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tu respuesta, incorrecta'**
  String get triviaOptionWrongSemantics;

  /// No description provided for @triviaFeedbackCorrect.
  ///
  /// In es, this message translates to:
  /// **'¡Correcto! Es {name}'**
  String triviaFeedbackCorrect(String name);

  /// No description provided for @triviaFeedbackWrong.
  ///
  /// In es, this message translates to:
  /// **'Incorrecto. Era {name}'**
  String triviaFeedbackWrong(String name);

  /// No description provided for @triviaFeedbackTimeout.
  ///
  /// In es, this message translates to:
  /// **'Se acabó el tiempo. Era {name}'**
  String triviaFeedbackTimeout(String name);

  /// No description provided for @triviaInsufficientTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos insuficientes para la trivia'**
  String get triviaInsufficientTitle;

  /// No description provided for @triviaInsufficientOfflineMessage.
  ///
  /// In es, this message translates to:
  /// **'Estás sin conexión y solo hay {available} de {required} Pokémon con imagen guardada en caché. Conéctate a Internet y explora el catálogo para guardar más imágenes antes de jugar offline.'**
  String triviaInsufficientOfflineMessage(int available, int required);

  /// No description provided for @triviaInsufficientOnlineMessage.
  ///
  /// In es, this message translates to:
  /// **'Se necesitan al menos {required} Pokémon con imagen disponible en caché para iniciar la trivia (actualmente hay {available}). Abre el catálogo para sincronizar más Pokémon o vuelve a intentarlo.'**
  String triviaInsufficientOnlineMessage(int available, int required);

  /// No description provided for @triviaInsufficientProgress.
  ///
  /// In es, this message translates to:
  /// **'{available} / {required} Pokémon disponibles en caché'**
  String triviaInsufficientProgress(int available, int required);

  /// No description provided for @triviaGoToCatalog.
  ///
  /// In es, this message translates to:
  /// **'Ir al catálogo'**
  String get triviaGoToCatalog;

  /// No description provided for @triviaRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get triviaRetry;

  /// No description provided for @triviaResultTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Partida finalizada!'**
  String get triviaResultTitle;

  /// No description provided for @triviaResultAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión del {percent} %'**
  String triviaResultAccuracy(int percent);

  /// No description provided for @triviaResultScoreLabel.
  ///
  /// In es, this message translates to:
  /// **'Puntuación'**
  String get triviaResultScoreLabel;

  /// No description provided for @triviaResultCorrectLabel.
  ///
  /// In es, this message translates to:
  /// **'Aciertos'**
  String get triviaResultCorrectLabel;

  /// No description provided for @triviaResultTimeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get triviaResultTimeLabel;

  /// No description provided for @triviaResultSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando resultado...'**
  String get triviaResultSaving;

  /// No description provided for @triviaResultSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el resultado en la base local.'**
  String get triviaResultSaveError;

  /// No description provided for @triviaResultSaved.
  ///
  /// In es, this message translates to:
  /// **'Resultado guardado localmente'**
  String get triviaResultSaved;

  /// No description provided for @triviaPlayAgain.
  ///
  /// In es, this message translates to:
  /// **'Jugar de nuevo'**
  String get triviaPlayAgain;

  /// No description provided for @triviaViewRanking.
  ///
  /// In es, this message translates to:
  /// **'Ver ranking'**
  String get triviaViewRanking;

  /// No description provided for @triviaViewAchievements.
  ///
  /// In es, this message translates to:
  /// **'Ver logros'**
  String get triviaViewAchievements;

  /// No description provided for @triviaElapsedSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds}s'**
  String triviaElapsedSeconds(int seconds);

  /// No description provided for @triviaElapsedMinutesSeconds.
  ///
  /// In es, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String triviaElapsedMinutesSeconds(int minutes, String seconds);

  /// No description provided for @triviaAchievementUnlockedSingle.
  ///
  /// In es, this message translates to:
  /// **'¡Logro desbloqueado!'**
  String get triviaAchievementUnlockedSingle;

  /// No description provided for @triviaAchievementUnlockedMultiple.
  ///
  /// In es, this message translates to:
  /// **'¡{count} logros desbloqueados!'**
  String triviaAchievementUnlockedMultiple(int count);

  /// No description provided for @triviaRankingError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el ranking local.'**
  String get triviaRankingError;

  /// No description provided for @triviaRankingEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay partidas registradas'**
  String get triviaRankingEmptyTitle;

  /// No description provided for @triviaRankingEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Completa una partida de trivia para aparecer en el ranking local Top 10.'**
  String get triviaRankingEmptyMessage;

  /// No description provided for @triviaRankingHeader.
  ///
  /// In es, this message translates to:
  /// **'Top 10 mejores partidas (local)'**
  String get triviaRankingHeader;

  /// No description provided for @triviaRankingCorrectCount.
  ///
  /// In es, this message translates to:
  /// **'{correct}/{total} aciertos'**
  String triviaRankingCorrectCount(int correct, int total);

  /// No description provided for @triviaAchievementsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los logros locales.'**
  String get triviaAchievementsError;

  /// No description provided for @triviaAchievementsSummary.
  ///
  /// In es, this message translates to:
  /// **'{unlocked} de {total} logros desbloqueados'**
  String triviaAchievementsSummary(int unlocked, int total);

  /// No description provided for @triviaAchievementUnlockedBadge.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado'**
  String get triviaAchievementUnlockedBadge;

  /// No description provided for @triviaAchievementLockedBadge.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get triviaAchievementLockedBadge;

  /// No description provided for @triviaAchievementRequirementLabel.
  ///
  /// In es, this message translates to:
  /// **'Requisito: {requirement}'**
  String triviaAchievementRequirementLabel(String requirement);

  /// No description provided for @triviaAchievementUnlockedOn.
  ///
  /// In es, this message translates to:
  /// **'Obtenido el {date}'**
  String triviaAchievementUnlockedOn(String date);

  /// No description provided for @achievementFirstGameTitle.
  ///
  /// In es, this message translates to:
  /// **'Primera partida'**
  String get achievementFirstGameTitle;

  /// No description provided for @achievementFirstGameDescription.
  ///
  /// In es, this message translates to:
  /// **'Completaste tu primera partida de trivia.'**
  String get achievementFirstGameDescription;

  /// No description provided for @achievementFirstGameRequirement.
  ///
  /// In es, this message translates to:
  /// **'Completa 1 partida de trivia'**
  String get achievementFirstGameRequirement;

  /// No description provided for @achievementPerfectScoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Maestro Pokédex'**
  String get achievementPerfectScoreTitle;

  /// No description provided for @achievementPerfectScoreDescription.
  ///
  /// In es, this message translates to:
  /// **'Acertaste todas las preguntas de una partida.'**
  String get achievementPerfectScoreDescription;

  /// No description provided for @achievementPerfectScoreRequirement.
  ///
  /// In es, this message translates to:
  /// **'Consigue 10/10 aciertos en una partida'**
  String get achievementPerfectScoreRequirement;

  /// No description provided for @achievementFiveGamesTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenador constante'**
  String get achievementFiveGamesTitle;

  /// No description provided for @achievementFiveGamesDescription.
  ///
  /// In es, this message translates to:
  /// **'Has completado 5 partidas de trivia.'**
  String get achievementFiveGamesDescription;

  /// No description provided for @achievementFiveGamesRequirement.
  ///
  /// In es, this message translates to:
  /// **'Juega 5 partidas completas'**
  String get achievementFiveGamesRequirement;

  /// No description provided for @achievementStreakFiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Racha imparable'**
  String get achievementStreakFiveTitle;

  /// No description provided for @achievementStreakFiveDescription.
  ///
  /// In es, this message translates to:
  /// **'Encadenaste 5 aciertos consecutivos.'**
  String get achievementStreakFiveDescription;

  /// No description provided for @achievementStreakFiveRequirement.
  ///
  /// In es, this message translates to:
  /// **'Acierta 5 preguntas seguidas en una partida'**
  String get achievementStreakFiveRequirement;

  /// No description provided for @achievementScore1000Title.
  ///
  /// In es, this message translates to:
  /// **'Mil puntos'**
  String get achievementScore1000Title;

  /// No description provided for @achievementScore1000Description.
  ///
  /// In es, this message translates to:
  /// **'Superaste los 1 000 puntos acumulados.'**
  String get achievementScore1000Description;

  /// No description provided for @achievementScore1000Requirement.
  ///
  /// In es, this message translates to:
  /// **'Acumula 1 000 puntos en total'**
  String get achievementScore1000Requirement;

  /// No description provided for @achievementScore5000Title.
  ///
  /// In es, this message translates to:
  /// **'Leyenda de la trivia'**
  String get achievementScore5000Title;

  /// No description provided for @achievementScore5000Description.
  ///
  /// In es, this message translates to:
  /// **'Superaste los 5 000 puntos acumulados.'**
  String get achievementScore5000Description;

  /// No description provided for @achievementScore5000Requirement.
  ///
  /// In es, this message translates to:
  /// **'Acumula 5 000 puntos en total'**
  String get achievementScore5000Requirement;

  /// No description provided for @catalogEyebrow.
  ///
  /// In es, this message translates to:
  /// **'POKÉDEX NACIONAL'**
  String get catalogEyebrow;

  /// No description provided for @catalogTitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo Pokémon'**
  String get catalogTitle;

  /// No description provided for @catalogLoadingSemantics.
  ///
  /// In es, this message translates to:
  /// **'Cargando catálogo'**
  String get catalogLoadingSemantics;

  /// No description provided for @catalogSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar Pokémon por nombre...'**
  String get catalogSearchHint;

  /// No description provided for @catalogSearchClearTooltip.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get catalogSearchClearTooltip;

  /// No description provided for @catalogFiltersButton.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get catalogFiltersButton;

  /// No description provided for @catalogFiltersButtonCount.
  ///
  /// In es, this message translates to:
  /// **'Filtros ({count})'**
  String catalogFiltersButtonCount(int count);

  /// No description provided for @catalogQuickClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get catalogQuickClear;

  /// No description provided for @catalogSortTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ordenar catálogo'**
  String get catalogSortTooltip;

  /// No description provided for @catalogSortNumberAsc.
  ///
  /// In es, this message translates to:
  /// **'Número (ascendente)'**
  String get catalogSortNumberAsc;

  /// No description provided for @catalogSortNumberDesc.
  ///
  /// In es, this message translates to:
  /// **'Número (descendente)'**
  String get catalogSortNumberDesc;

  /// No description provided for @catalogSortNameAsc.
  ///
  /// In es, this message translates to:
  /// **'Nombre (A → Z)'**
  String get catalogSortNameAsc;

  /// No description provided for @catalogSortNameDesc.
  ///
  /// In es, this message translates to:
  /// **'Nombre (Z → A)'**
  String get catalogSortNameDesc;

  /// No description provided for @catalogSortStatsDesc.
  ///
  /// In es, this message translates to:
  /// **'Total base (mayor a menor)'**
  String get catalogSortStatsDesc;

  /// No description provided for @catalogSortStatsAsc.
  ///
  /// In es, this message translates to:
  /// **'Total base (menor a mayor)'**
  String get catalogSortStatsAsc;

  /// No description provided for @catalogSortShortNumber.
  ///
  /// In es, this message translates to:
  /// **'Número {arrow}'**
  String catalogSortShortNumber(String arrow);

  /// No description provided for @catalogSortShortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre {arrow}'**
  String catalogSortShortName(String arrow);

  /// No description provided for @catalogSortShortStats.
  ///
  /// In es, this message translates to:
  /// **'Total base {arrow}'**
  String catalogSortShortStats(String arrow);

  /// No description provided for @catalogPartialBanner.
  ///
  /// In es, this message translates to:
  /// **'Catálogo parcial: {synced} de {total} descargados'**
  String catalogPartialBanner(int synced, int total);

  /// No description provided for @catalogFilterSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtrar catálogo'**
  String get catalogFilterSheetTitle;

  /// No description provided for @catalogFilterClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get catalogFilterClear;

  /// No description provided for @catalogFilterDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get catalogFilterDone;

  /// No description provided for @catalogFilterTypesTitle.
  ///
  /// In es, this message translates to:
  /// **'Tipos'**
  String get catalogFilterTypesTitle;

  /// No description provided for @catalogFilterNoTypes.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tipos descargados.'**
  String get catalogFilterNoTypes;

  /// No description provided for @catalogFilterGenerationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get catalogFilterGenerationsTitle;

  /// No description provided for @catalogFilterNoGenerations.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay generaciones descargadas.'**
  String get catalogFilterNoGenerations;

  /// No description provided for @catalogGenerationWithRegion.
  ///
  /// In es, this message translates to:
  /// **'Gen {id} · {region}'**
  String catalogGenerationWithRegion(int id, String region);

  /// No description provided for @catalogGenerationNumber.
  ///
  /// In es, this message translates to:
  /// **'Generación {id}'**
  String catalogGenerationNumber(int id);

  /// No description provided for @catalogNoResultsLabel.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get catalogNoResultsLabel;

  /// No description provided for @catalogNoResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron Pokémon'**
  String get catalogNoResultsTitle;

  /// No description provided for @catalogNoResultsMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueba ajustando el texto de búsqueda o quitando alguno de los filtros activos.'**
  String get catalogNoResultsMessage;

  /// No description provided for @catalogClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get catalogClearFilters;

  /// No description provided for @catalogEmptyOfflineLabel.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get catalogEmptyOfflineLabel;

  /// No description provided for @catalogEmptyOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a Internet para descargar el catálogo'**
  String get catalogEmptyOfflineTitle;

  /// No description provided for @catalogEmptyOfflineMessage.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay Pokémon guardados en este dispositivo. Cuando vuelvas a tener conexión, el catálogo se descargará automáticamente.'**
  String get catalogEmptyOfflineMessage;

  /// No description provided for @catalogEmptyOnlineLabel.
  ///
  /// In es, this message translates to:
  /// **'Sin datos'**
  String get catalogEmptyOnlineLabel;

  /// No description provided for @catalogEmptyOnlineTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el catálogo'**
  String get catalogEmptyOnlineTitle;

  /// No description provided for @catalogEmptyOnlineMessage.
  ///
  /// In es, this message translates to:
  /// **'Intenta de nuevo para descargar los Pokémon desde PokeAPI.'**
  String get catalogEmptyOnlineMessage;

  /// No description provided for @catalogErrorLabel.
  ///
  /// In es, this message translates to:
  /// **'Error de carga'**
  String get catalogErrorLabel;

  /// No description provided for @catalogErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el catálogo'**
  String get catalogErrorTitle;

  /// No description provided for @catalogWaitingConnection.
  ///
  /// In es, this message translates to:
  /// **'Esperando conexión'**
  String get catalogWaitingConnection;

  /// No description provided for @catalogRetryNow.
  ///
  /// In es, this message translates to:
  /// **'Reintentar ahora'**
  String get catalogRetryNow;

  /// No description provided for @catalogRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get catalogRetry;

  /// No description provided for @catalogFailureNetwork.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión a Internet.'**
  String get catalogFailureNetwork;

  /// No description provided for @catalogFailureTimeout.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI tardó demasiado en responder.'**
  String get catalogFailureTimeout;

  /// No description provided for @catalogFailureRateLimit.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI limitó las peticiones. Espera un momento.'**
  String get catalogFailureRateLimit;

  /// No description provided for @catalogFailureServer.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI no está disponible en este momento.'**
  String get catalogFailureServer;

  /// No description provided for @catalogFailureGeneric.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error al descargar los datos.'**
  String get catalogFailureGeneric;

  /// No description provided for @pokemonTileSemantics.
  ///
  /// In es, this message translates to:
  /// **'{name}, número {number}, tipo {types}'**
  String pokemonTileSemantics(String name, int number, String types);

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón de un Pokémon en el catálogo o en su detalle para guardarlo aquí. Tus favoritos se pueden ver sin conexión.'**
  String get favoritesEmptyMessage;

  /// No description provided for @favoritesExploreCatalog.
  ///
  /// In es, this message translates to:
  /// **'Explorar el catálogo'**
  String get favoritesExploreCatalog;

  /// No description provided for @favoritesLoadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los favoritos'**
  String get favoritesLoadErrorTitle;

  /// No description provided for @favoritesLoadErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error al leer los datos guardados'**
  String get favoritesLoadErrorMessage;

  /// No description provided for @favoritesLoadingSemantics.
  ///
  /// In es, this message translates to:
  /// **'Cargando favoritos'**
  String get favoritesLoadingSemantics;

  /// No description provided for @favoritesCountSingle.
  ///
  /// In es, this message translates to:
  /// **'1 favorito'**
  String get favoritesCountSingle;

  /// No description provided for @favoritesCountPlural.
  ///
  /// In es, this message translates to:
  /// **'{count} favoritos'**
  String favoritesCountPlural(int count);

  /// No description provided for @favoriteAddLabel.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get favoriteAddLabel;

  /// No description provided for @favoriteRemoveLabel.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get favoriteRemoveLabel;

  /// No description provided for @detailShareCardTooltip.
  ///
  /// In es, this message translates to:
  /// **'Compartir tarjeta'**
  String get detailShareCardTooltip;

  /// No description provided for @detailLoadingSemantics.
  ///
  /// In es, this message translates to:
  /// **'Cargando Pokémon'**
  String get detailLoadingSemantics;

  /// No description provided for @detailOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin datos offline'**
  String get detailOfflineTitle;

  /// No description provided for @detailOfflineMessage.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon todavía no está guardado en el dispositivo. Conéctate a internet para descargarlo.'**
  String get detailOfflineMessage;

  /// No description provided for @detailUnavailableTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokémon no disponible'**
  String get detailUnavailableTitle;

  /// No description provided for @detailUnavailableMessage.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon todavía no está en el catálogo local.'**
  String get detailUnavailableMessage;

  /// No description provided for @detailErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el detalle'**
  String get detailErrorTitle;

  /// No description provided for @detailErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error al leer los datos guardados.'**
  String get detailErrorMessage;

  /// No description provided for @detailSectionForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get detailSectionForms;

  /// No description provided for @detailSectionStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas base'**
  String get detailSectionStats;

  /// No description provided for @detailStatsTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {total}'**
  String detailStatsTotal(int total);

  /// No description provided for @detailSectionAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get detailSectionAbilities;

  /// No description provided for @detailAbilityHidden.
  ///
  /// In es, this message translates to:
  /// **'Oculta'**
  String get detailAbilityHidden;

  /// No description provided for @detailNoAbilities.
  ///
  /// In es, this message translates to:
  /// **'Sin habilidades registradas.'**
  String get detailNoAbilities;

  /// No description provided for @detailSectionMatchups.
  ///
  /// In es, this message translates to:
  /// **'Debilidades'**
  String get detailSectionMatchups;

  /// No description provided for @detailSectionEvolutions.
  ///
  /// In es, this message translates to:
  /// **'Evoluciones'**
  String get detailSectionEvolutions;

  /// No description provided for @detailNoEvolutions.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona.'**
  String get detailNoEvolutions;

  /// No description provided for @detailEvolutionCurrentSemantics.
  ///
  /// In es, this message translates to:
  /// **'{name}, el Pokémon actual'**
  String detailEvolutionCurrentSemantics(String name);

  /// No description provided for @detailEvolutionOpenSemantics.
  ///
  /// In es, this message translates to:
  /// **'Abrir {name}'**
  String detailEvolutionOpenSemantics(String name);

  /// No description provided for @detailSectionMetadata.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get detailSectionMetadata;

  /// No description provided for @detailMetadataHeight.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get detailMetadataHeight;

  /// No description provided for @detailMetadataWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get detailMetadataWeight;

  /// No description provided for @detailMetadataBaseExperience.
  ///
  /// In es, this message translates to:
  /// **'Experiencia base'**
  String get detailMetadataBaseExperience;

  /// No description provided for @detailMetadataCaptureRate.
  ///
  /// In es, this message translates to:
  /// **'Ratio de captura'**
  String get detailMetadataCaptureRate;

  /// No description provided for @detailMetadataBaseHappiness.
  ///
  /// In es, this message translates to:
  /// **'Felicidad base'**
  String get detailMetadataBaseHappiness;

  /// No description provided for @detailMetadataEggGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos huevo'**
  String get detailMetadataEggGroups;

  /// No description provided for @detailSectionGames.
  ///
  /// In es, this message translates to:
  /// **'Juegos'**
  String get detailSectionGames;

  /// No description provided for @detailSectionMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get detailSectionMoves;

  /// No description provided for @detailPendingDownload.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de descarga'**
  String get detailPendingDownload;

  /// No description provided for @detailNoMoves.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon no tiene movimientos registrados.'**
  String get detailNoMoves;

  /// No description provided for @detailNoMovesForMethod.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos con este método en este juego.'**
  String get detailNoMovesForMethod;

  /// No description provided for @detailMovesCountSingle.
  ///
  /// In es, this message translates to:
  /// **'1 movimiento'**
  String get detailMovesCountSingle;

  /// No description provided for @detailMovesCountPlural.
  ///
  /// In es, this message translates to:
  /// **'{count} movimientos'**
  String detailMovesCountPlural(int count);

  /// No description provided for @detailMovesMethodLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Por nivel'**
  String get detailMovesMethodLevelUp;

  /// No description provided for @detailMovesMethodMachine.
  ///
  /// In es, this message translates to:
  /// **'MT / MO'**
  String get detailMovesMethodMachine;

  /// No description provided for @detailMovesMethodEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get detailMovesMethodEgg;

  /// No description provided for @detailMovesMethodTutor.
  ///
  /// In es, this message translates to:
  /// **'Tutor'**
  String get detailMovesMethodTutor;

  /// No description provided for @detailMovesSortLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get detailMovesSortLevel;

  /// No description provided for @detailMovesSortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get detailMovesSortName;

  /// No description provided for @detailMoveClassPhysical.
  ///
  /// In es, this message translates to:
  /// **'Físico'**
  String get detailMoveClassPhysical;

  /// No description provided for @detailMoveClassSpecial.
  ///
  /// In es, this message translates to:
  /// **'Especial'**
  String get detailMoveClassSpecial;

  /// No description provided for @detailMoveClassStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get detailMoveClassStatus;

  /// No description provided for @detailMovePower.
  ///
  /// In es, this message translates to:
  /// **'Poder {value}'**
  String detailMovePower(String value);

  /// No description provided for @detailMoveAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión {value}'**
  String detailMoveAccuracy(String value);

  /// No description provided for @detailMoveInitialLevel.
  ///
  /// In es, this message translates to:
  /// **'Inicial'**
  String get detailMoveInitialLevel;

  /// No description provided for @detailMoveLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String detailMoveLevel(int level);

  /// No description provided for @detailMatchupWeak4.
  ///
  /// In es, this message translates to:
  /// **'×4 Muy débil'**
  String get detailMatchupWeak4;

  /// No description provided for @detailMatchupWeak2.
  ///
  /// In es, this message translates to:
  /// **'×2 Débil'**
  String get detailMatchupWeak2;

  /// No description provided for @detailMatchupResistHalf.
  ///
  /// In es, this message translates to:
  /// **'×½ Resiste'**
  String get detailMatchupResistHalf;

  /// No description provided for @detailMatchupResistQuarter.
  ///
  /// In es, this message translates to:
  /// **'×¼ Resiste mucho'**
  String get detailMatchupResistQuarter;

  /// No description provided for @detailMatchupImmune.
  ///
  /// In es, this message translates to:
  /// **'×0 Inmune'**
  String get detailMatchupImmune;

  /// No description provided for @detailStatHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get detailStatHp;

  /// No description provided for @detailStatAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque'**
  String get detailStatAttack;

  /// No description provided for @detailStatDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa'**
  String get detailStatDefense;

  /// No description provided for @detailStatSpAtk.
  ///
  /// In es, this message translates to:
  /// **'At. Esp.'**
  String get detailStatSpAtk;

  /// No description provided for @detailStatSpDef.
  ///
  /// In es, this message translates to:
  /// **'Def. Esp.'**
  String get detailStatSpDef;

  /// No description provided for @detailStatSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get detailStatSpeed;

  /// No description provided for @detailStatSemantics.
  ///
  /// In es, this message translates to:
  /// **'{stat}: {value}, {percent} por ciento del máximo de {max}'**
  String detailStatSemantics(String stat, int value, String percent, int max);

  /// No description provided for @detailShinyToggleTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver forma variocolor'**
  String get detailShinyToggleTooltip;

  /// No description provided for @detailArtworkSemantics.
  ///
  /// In es, this message translates to:
  /// **'Ilustración de {name}'**
  String detailArtworkSemantics(String name);

  /// No description provided for @detailArtworkShinySemantics.
  ///
  /// In es, this message translates to:
  /// **'Ilustración variocolor de {name}'**
  String detailArtworkShinySemantics(String name);

  /// No description provided for @cardScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta para compartir'**
  String get cardScreenTitle;

  /// No description provided for @cardPreparingSemantics.
  ///
  /// In es, this message translates to:
  /// **'Preparando la tarjeta'**
  String get cardPreparingSemantics;

  /// No description provided for @cardShareButton.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get cardShareButton;

  /// No description provided for @cardShareError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar la imagen. Inténtalo de nuevo.'**
  String get cardShareError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
