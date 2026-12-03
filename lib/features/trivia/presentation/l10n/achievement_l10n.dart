import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';

extension AchievementL10n on Achievement {
  String titleFor(AppLocalizations l10n) => switch (this) {
    Achievement.firstGame => l10n.achievementFirstGameTitle,
    Achievement.perfectScore => l10n.achievementPerfectScoreTitle,
    Achievement.fiveGames => l10n.achievementFiveGamesTitle,
    Achievement.streakFive => l10n.achievementStreakFiveTitle,
    Achievement.score1000 => l10n.achievementScore1000Title,
    Achievement.score5000 => l10n.achievementScore5000Title,
  };

  String descriptionFor(AppLocalizations l10n) => switch (this) {
    Achievement.firstGame => l10n.achievementFirstGameDescription,
    Achievement.perfectScore => l10n.achievementPerfectScoreDescription,
    Achievement.fiveGames => l10n.achievementFiveGamesDescription,
    Achievement.streakFive => l10n.achievementStreakFiveDescription,
    Achievement.score1000 => l10n.achievementScore1000Description,
    Achievement.score5000 => l10n.achievementScore5000Description,
  };

  String requirementFor(AppLocalizations l10n) => switch (this) {
    Achievement.firstGame => l10n.achievementFirstGameRequirement,
    Achievement.perfectScore => l10n.achievementPerfectScoreRequirement,
    Achievement.fiveGames => l10n.achievementFiveGamesRequirement,
    Achievement.streakFive => l10n.achievementStreakFiveRequirement,
    Achievement.score1000 => l10n.achievementScore1000Requirement,
    Achievement.score5000 => l10n.achievementScore5000Requirement,
  };
}
