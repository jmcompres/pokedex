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
